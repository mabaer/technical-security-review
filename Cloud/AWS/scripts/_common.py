# SPDX-License-Identifier: MIT
"""Shared, read-only AWS CLI v2 collection helpers. Run only trusted TSR code."""
from __future__ import annotations

import argparse
import datetime as dt
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from dataclasses import dataclass
from pathlib import Path
from typing import Callable


class CollectionError(RuntimeError):
    pass


@dataclass(frozen=True)
class Check:
    title: str
    mode: str
    scope: str
    run: Callable


def utc_now():
    return dt.datetime.now(dt.timezone.utc).isoformat()


def validate_target(account, region, principal):
    if not isinstance(account, str) or not re.fullmatch(r"[0-9]{12}", account):
        raise CollectionError("Expected a 12-digit account ID")
    if not isinstance(region, str) or not re.fullmatch(r"(?:us|eu|ap|sa|ca|me|af|il|mx)-[a-z]+-[0-9]+", region):
        raise CollectionError("An explicit commercial AWS region is required")
    # The exact session ARN, not its underlying IAM role ARN, is required.
    if not isinstance(principal, str) or not re.fullmatch(
        rf"arn:aws:(?:iam::{account}:user/[^\s]+|sts::{account}:(?:assumed-role|federated-user)/[^\s]+)", principal
    ):
        raise CollectionError("Expected a non-root principal ARN in the approved commercial account")


def isolated_environment(directory, source):
    # Copy only trusted OS execution settings and caller-provided credentials.
    # Do not inherit profiles, custom endpoints, proxies, CA overrides, plugins,
    # web identity, credential_process, container or metadata providers.
    keys = {"PATH", "SYSTEMROOT", "WINDIR", "TEMP", "TMP", "TMPDIR", "LANG", "LC_ALL", "LC_CTYPE", "PATHEXT"}
    env = {k: v for k, v in source.items() if k.upper() in keys}
    for key in ("AWS_ACCESS_KEY_ID", "AWS_SECRET_ACCESS_KEY", "AWS_SESSION_TOKEN"):
        value = source.get(key)
        if not value:
            raise CollectionError("Caller-established temporary environment credentials are required")
        env[key] = value
    root = Path(directory)
    for name in ("config", "credentials", "boto.cfg"):
        (root / name).write_text("", encoding="utf-8")
    env.update({
        "HOME": str(root), "USERPROFILE": str(root),
        "AWS_CONFIG_FILE": str(root / "config"),
        "AWS_SHARED_CREDENTIALS_FILE": str(root / "credentials"),
        "BOTO_CONFIG": str(root / "boto.cfg"),
        "AWS_EC2_METADATA_DISABLED": "true", "AWS_IGNORE_CONFIGURED_ENDPOINT_URLS": "true",
        "AWS_STS_REGIONAL_ENDPOINTS": "regional", "AWS_MAX_ATTEMPTS": "1",
        "AWS_RETRY_MODE": "standard", "AWS_PAGER": "", "AWS_CLI_AUTO_PROMPT": "off",
        "AWS_CLI_FILE_ENCODING": "UTF-8",
    })
    return env


class Session:
    def __init__(self, account, region, principal, directory, max_pages=20):
        validate_target(account, region, principal)
        if not 1 <= max_pages <= 100:
            raise CollectionError("Max pages must be between 1 and 100")
        self.account, self.region, self.principal = account, region, principal
        self.max_pages = max_pages
        self.env = isolated_environment(directory, os.environ)
        # Resolve the caller's trusted AWS CLI once. No shell or command strings.
        executable = shutil.which("aws")
        if not executable:
            raise CollectionError("AWS CLI v2 not found on trusted PATH")
        self.executable = str(Path(executable).resolve())
        self.identity = None
        try:
            version = subprocess.run([self.executable, "--version"], env=self.env,
                stdin=subprocess.DEVNULL, capture_output=True, timeout=15, check=False)
        except (OSError, subprocess.TimeoutExpired):
            raise CollectionError("Cannot verify AWS CLI version") from None
        if version.returncode or not (version.stdout + version.stderr).startswith(b"aws-cli/2."):
            raise CollectionError("AWS CLI v2 required")
        self.verify()

    def _call(self, service, operation, args, query):
        # Operations and arguments are authored in trusted domain scripts, not
        # received from user input. This helper is not a sandbox for untrusted code.
        cmd = [self.executable, service, operation, *args,
               "--region", self.region, "--output", "json", "--query", query,
               "--no-cli-pager", "--no-cli-auto-prompt", "--cli-connect-timeout", "10",
               "--cli-read-timeout", "30"]
        try:
            result = subprocess.run(cmd, env=self.env, stdin=subprocess.DEVNULL,
                capture_output=True, timeout=60, check=False)
        except (OSError, subprocess.TimeoutExpired):
            raise CollectionError("AWS CLI launch or timeout failure") from None
        if result.returncode:
            # Never include raw stderr, command arguments, or credential material.
            # Recognize a small set of stable AWS error codes only.
            codes = (b"AccessDenied", b"UnauthorizedOperation", b"NoSuchEntity",
                     b"ExpiredToken", b"InvalidClientTokenId", b"Throttling", b"TooManyRequests")
            code = next((x.decode() for x in codes if x in result.stderr), "unclassified")
            raise CollectionError(f"AWS CLI failed ({code}, exit {result.returncode})")
        try:
            return json.loads(result.stdout.decode("utf-8"))
        except (ValueError, UnicodeError):
            raise CollectionError("Invalid JSON response") from None

    def verify(self):
        identity = self._call("sts", "get-caller-identity", ["--no-paginate"],
                              "{Account:Account,Arn:Arn,UserId:UserId}")
        if (not isinstance(identity, dict) or identity.get("Account") != self.account
            or identity.get("Arn") != self.principal or not isinstance(identity.get("UserId"), str)
            or not identity["UserId"]):
            raise CollectionError("Account, partition or principal mismatch")
        if self.identity is not None and identity != self.identity:
            raise CollectionError("Principal identity changed during collection")
        self.identity = identity

    def read(self, service, operation, query, args=(), required=()):
        self.verify()
        result = self._call(service, operation, [*args, "--no-paginate"], query)
        self.verify()
        if not isinstance(result, dict) or any(result.get(key) is None for key in required):
            raise CollectionError("Expected response fields missing or unavailable")
        return result

    def list_rows(self, service, operation, expression, args=(), id_field="Arn", required=(), account_arn=False):
        # Use the CLI's opaque resume token with JSON output. Do not mix service
        # markers and CLI tokens. An entire CLI batch is bounded by the timeout.
        rows, seen, tokens = [], set(), set()
        token = None
        for _ in range(self.max_pages):
            options = [*args, "--page-size", "100", "--max-items", "100"]
            if token is not None:
                options.append("--starting-token=" + token)
            self.verify()
            page = self._call(service, operation, options, "{Rows:" + expression + ",NextToken:NextToken}")
            self.verify()
            if not isinstance(page, dict) or set(page) != {"Rows", "NextToken"} or not isinstance(page["Rows"], list) or len(page["Rows"]) > 100:
                raise CollectionError("Invalid pagination response")
            for row in page["Rows"]:
                if not isinstance(row, dict) or any(row.get(k) is None for k in required):
                    raise CollectionError("Invalid inventory row")
                identifier = row.get(id_field)
                if not isinstance(identifier, str) or not identifier or identifier in seen:
                    raise CollectionError("Missing or duplicate inventory identifier")
                if account_arn and not identifier.startswith(f"arn:aws:iam::{self.account}:"):
                    raise CollectionError("Out-of-account IAM inventory row")
                seen.add(identifier)
                rows.append(row)
            token = page["NextToken"]
            if token is None:
                return rows
            if not isinstance(token, str) or not token or token in tokens:
                raise CollectionError("Invalid or repeated pagination token")
            tokens.add(token)
        raise CollectionError("Pagination limit reached; inventory not returned")


def run_module(checks):
    parser = argparse.ArgumentParser(description="Authorized AWS configuration evidence")
    parser.add_argument("--expected-account-id")
    parser.add_argument("--region")
    parser.add_argument("--expected-principal-arn")
    parser.add_argument("--check-id", nargs="+")
    parser.add_argument("--max-pages", type=int, default=20, choices=range(1, 101), metavar="1..100")
    parser.add_argument("--list", action="store_true", help="Offline automated check inventory")
    args = parser.parse_args()
    if args.list:
        if args.check_id:
            parser.error("--list cannot be combined with --check-id")
        for check_id, check in checks.items():
            print(json.dumps({"CheckId": check_id, "Title": check.title, "Mode": check.mode, "Scope": check.scope}))
        return 0
    selected = args.check_id if args.check_id is not None else [k for k, v in checks.items() if v.mode == "Default"]
    if len(set(selected)) != len(selected) or any(k not in checks for k in selected):
        parser.error("Unknown or duplicate automated check ID")
    if not selected:
        parser.error("No default checks; explicitly select approved opt-in IDs")
    try:
        validate_target(args.expected_account_id, args.region, args.expected_principal_arn)
        with tempfile.TemporaryDirectory(prefix="tsr-aws-") as directory:
            session = Session(args.expected_account_id, args.region, args.expected_principal_arn, directory, args.max_pages)
            for check_id in selected:
                check = checks[check_id]
                record = {"CheckId": check_id, "Title": check.title, "Mode": check.mode, "Scope": check.scope,
                          "AccountId": session.account, "Region": session.region}
                try:
                    session.verify()
                    data = check.run(session)
                    session.verify()
                except CollectionError as error:
                    status = "access_denied" if "(AccessDenied," in str(error) or "(UnauthorizedOperation," in str(error) else "error"
                    print(json.dumps({**record, "CollectedAtUtc": utc_now(), "Status": status, "Error": str(error)}), flush=True)
                    return 1
                print(json.dumps({**record, "CollectedAtUtc": utc_now(), "Status": "collected", "Data": data}, ensure_ascii=True), flush=True)
        return 0
    except CollectionError as error:
        print(f"Collection stopped: {error}", file=sys.stderr)
        return 1
    except (OSError, ValueError):
        print("Collection stopped: local execution or response failure", file=sys.stderr)
        return 1

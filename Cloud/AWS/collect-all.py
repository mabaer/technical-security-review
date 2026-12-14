# SPDX-License-Identifier: MIT
"""Collect explicitly authorized AWS configuration metadata using trusted local modules."""
from __future__ import annotations

import importlib.util
from pathlib import Path
import re
import sys

SCRIPTS = Path(__file__).resolve().parent / 'scripts'
sys.path.insert(0, str(SCRIPTS))
from _common import Check, CollectionError, run_module

# Fixed local modules, in review order; no plugin or arbitrary path discovery.
MODULES = (
    ('system-information', 'SYS'),
    ('security-configuration', 'CFG'),
    ('privilege-management', 'PRV'),
    ('network-security', 'NET'),
    ('encryption-and-key-management', 'ENC'),
    ('data-protection-and-storage', 'DAT'),
    ('resource-access-control', 'ACL'),
    ('compute-and-container-security', 'SVC'),
    ('applications-and-workload-identities', 'APP'),
    ('supply-chain-and-component-integrity', 'SUP'),
    ('patch-and-update-management', 'PAT'),
    ('logging-and-auditing', 'LOG'),
    ('security-protection', 'PRO'),
    ('backup-and-recovery', 'BAK'),
    ('integration-and-trust-boundaries', 'INT'),
)


def load_checks():
    checks = {}
    for name, prefix in MODULES:
        path = SCRIPTS / (name + '.py')
        if not path.is_file() or path.resolve().parent != SCRIPTS.resolve():
            raise CollectionError('Missing or invalid local domain script')
        spec = importlib.util.spec_from_file_location('_tsr_aws_' + prefix.lower(), path)
        if spec is None or spec.loader is None:
            raise CollectionError('Cannot load local domain script')
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        definitions = getattr(module, 'CHECKS', None)
        if not isinstance(definitions, dict) or not definitions:
            raise CollectionError('Missing automated check definitions')
        for check_id, check in definitions.items():
            if (not isinstance(check_id, str) or not re.fullmatch(rf'AWS-{prefix}-[0-9]{{3}}', check_id)
                or check_id in checks or not isinstance(check, Check)
                or check.mode not in ('Default', 'Opt-in')
                or check.scope not in ('Connection', 'Account', 'Region')
                or not isinstance(check.title, str) or not check.title.strip()
                or not callable(check.run)):
                raise CollectionError('Invalid or duplicate automated check definition')
            checks[check_id] = check
    return checks


def main():
    try:
        checks = load_checks()
    except (CollectionError, ImportError, OSError, SyntaxError):
        print('Collection stopped: local automated inventory validation failed', file=sys.stderr)
        return 1
    # One call to the existing runner, one Session and credential snapshot.
    # The runner validates all selected IDs before any CLI invocation.
    return run_module(checks)


if __name__ == '__main__':
    raise SystemExit(main())

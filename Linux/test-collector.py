#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""Offline synthetic orchestration tests. No real assessment commands run."""
import pathlib
import shlex
import shutil
import subprocess
import tempfile
import unittest

COLLECTOR = pathlib.Path(__file__).with_name('collect-all.sh')
CHECK = 'LIN-SYS-001'
TITLE = 'Synthetic test'


def envelope(check=CHECK, title=TITLE, status='collected', evidence=''):
    return (f'\n=== {check} | {title} ===\n'
            'CollectedAtUtc: 2026-01-01T00:00:00Z\nEvidence:\n'
            f'{evidence}CollectionStatus: {status}\n=== END {check} ===\n')


class CollectorTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory(prefix='tsr synthetic ')
        self.addCleanup(temp.cleanup)
        self.root = pathlib.Path(temp.name)
        shutil.copyfile(COLLECTOR, self.root / 'collect-all.sh')
        (self.root / 'scripts').mkdir()

    def stub(self, name='synthetic', check=CHECK, title=TITLE, mode='Default',
             output='', rc=0, diagnostic=''):
        listing = shlex.quote(f'{check}\t{title}\t{mode}\n')
        body = (f'#!/bin/bash\nif [[ $1 == --list-checks ]]; then\n'
                f'    printf %s {listing}; exit 0\nfi\n'
                f'[[ $1 == --check-id && $2 == {shlex.quote(check)} ]] || exit 2\n'
                f'printf %s {shlex.quote(output)}\n'
                f'printf %s {shlex.quote(diagnostic)} >&2\nexit {rc}\n')
        (self.root / 'scripts' / (name + '.sh')).write_text(body)

    def invoke(self, *args):
        return subprocess.run(['bash', str(self.root / 'collect-all.sh'), *args],
                              cwd='/', capture_output=True, timeout=15)

    def assert_result(self, output, child_rc, expected_rc, expected_summary,
                      diagnostic=''):
        self.stub(output=output, rc=child_rc, diagnostic=diagnostic)
        result = self.invoke()
        self.assertEqual(result.returncode, expected_rc, result.stderr)
        self.assertEqual(result.stdout, output.encode())
        self.assertIn(expected_summary.encode(), result.stderr)
        if diagnostic:
            self.assertIn(diagnostic.encode(), result.stderr)
        return result

    def test_complete_zero_rows(self):
        self.assert_result(envelope(), 0, 0, '1 completed/not applicable; 0 incomplete/error')

    def test_evidence_and_diagnostics_preserved(self):
        self.assert_result(envelope(evidence='  a\\b\t  \n\n=== ordinary text ===\n'), 0, 0,
                           '1 completed/not applicable', 'synthetic diagnostic\n')

    def test_not_applicable(self):
        self.assert_result(envelope(status='not_applicable'), 0, 0, '1 completed/not applicable')

    def test_incomplete_statuses(self):
        for status in ('partial', 'not_supported', 'access_denied', 'error'):
            with self.subTest(status=status):
                self.assert_result(envelope(status=status), 1, 1, '0 completed/not applicable; 1 incomplete/error')

    def test_missing_result(self):
        result = self.assert_result('', 0, 1, '0 completed/not applicable; 1 incomplete/error')
        self.assertIn(b'missing or malformed result', result.stderr)

    def test_malformed_envelopes(self):
        valid = envelope()
        cases = {
            'wrong ID': envelope(check='LIN-SYS-002'),
            'wrong title': envelope(title='Wrong title'),
            'duplicate block': valid + valid,
            'wrong end': valid.replace('END LIN-SYS-001', 'END LIN-SYS-002'),
            'missing end': valid[:valid.index('=== END')],
            'missing status': valid.replace('CollectionStatus: collected\n', ''),
            'duplicate status': valid.replace('CollectionStatus: collected\n', 'CollectionStatus: collected\nCollectionStatus: collected\n'),
            'unknown status': envelope(status='unknown'),
            'no final newline': valid.rstrip('\n'),
            'trailing output': valid + 'unexpected\n',
            'leading output': 'unexpected\n' + valid,
            'missing evidence header': valid.replace('Evidence:\n', ''),
            'missing timestamp': valid.replace('CollectedAtUtc: 2026-01-01T00:00:00Z\n', ''),
        }
        for label, output in cases.items():
            with self.subTest(label=label):
                result = self.assert_result(output, 0, 1, '0 completed/not applicable; 1 incomplete/error')
                self.assertIn(b'missing or malformed result', result.stderr)

    def test_exit_status_mismatch(self):
        for status, rc in (('collected', 1), ('partial', 0), ('collected', 2), ('partial', 7)):
            with self.subTest(status=status, rc=rc):
                result = self.assert_result(envelope(status=status), rc, 1, '1 incomplete/error')
                self.assertIn(b'exit/status mismatch', result.stderr)

    def test_child_interrupts_stop_collection(self):
        for rc in (130, 143):
            with self.subTest(rc=rc):
                self.stub(name='a', rc=rc, output='partial output\n')
                self.stub(name='b', check='LIN-SYS-002', output=envelope(check='LIN-SYS-002'))
                result = self.invoke()
                self.assertEqual(result.returncode, rc)
                self.assertEqual(result.stdout, b'partial output\n')
                self.assertIn(b'interrupted during LIN-SYS-001', result.stderr)

    def test_continue_after_invalid_output(self):
        self.stub(name='a')
        valid = envelope(check='LIN-SYS-002')
        self.stub(name='b', check='LIN-SYS-002', output=valid)
        result = self.invoke()
        self.assertEqual(result.returncode, 1)
        self.assertEqual(result.stdout, valid.encode())
        self.assertIn(b'1 completed/not applicable; 1 incomplete/error', result.stderr)

    def test_default_and_explicit_opt_in(self):
        self.stub(name='a', output=envelope())
        other = envelope(check='LIN-SYS-002')
        self.stub(name='b', check='LIN-SYS-002', mode='Opt-in', output=other)
        result = self.invoke()
        self.assertEqual(result.returncode, 0)
        self.assertEqual(result.stdout, envelope().encode())
        result = self.invoke('--check-id', 'LIN-SYS-002', '--check-id', 'LIN-SYS-002')
        self.assertEqual(result.returncode, 0)
        self.assertEqual(result.stdout, other.encode())

    def test_inventory_and_rejection(self):
        self.stub(output=envelope())
        result = self.invoke('--list-checks')
        self.assertEqual(result.returncode, 0)
        self.assertEqual(result.stdout, b'LIN-SYS-001\tSynthetic test\tDefault\tsynthetic\n')
        result = self.invoke('--check-id', 'LIN-SYS-999')
        self.assertEqual(result.returncode, 2)
        self.assertEqual(result.stdout, b'')


if __name__ == '__main__':
    unittest.main(verbosity=2)

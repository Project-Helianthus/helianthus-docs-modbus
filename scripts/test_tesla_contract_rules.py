#!/usr/bin/env python3
"""Prove that every Tesla contract rule is load-bearing and that bad rule tables fail closed."""
import hashlib
import importlib.util
import json
from pathlib import Path
import re
import subprocess
import sys
import tempfile
import unittest
from unittest import mock

ROOT = Path(__file__).resolve().parent.parent
RULES = ROOT / 'scripts/tesla_contract_rules.json'
CHECKER = ROOT / 'scripts/check_tesla_contract.py'
GATE = ROOT / 'scripts/check_docs.sh'
TESLA = 'protocols/tesla/'
TEDAPI = TESLA + 'tedapi-specification.md'
RS485 = TESLA + 'rs485-site-controller-protocol.md'

sys.dont_write_bytecode = True
SPEC = importlib.util.spec_from_file_location('check_tesla_contract', CHECKER)
ENGINE = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(ENGINE)

# One synthetic line per contract that carries forbidden rules.
PROBES = {
    'legacy_public_protocol': 'These canonical facts are synthetic.',
    'generation': 'Minimum version 24.28.3 qualifies this profile.',
    'current_limit_operation': 'gateway.example.internal:1502',
    'read_acquisition': '192.0.2.1',
}


class TeslaContractRules(unittest.TestCase):
    def setUp(self):
        (ROOT / '.tmp').mkdir(exist_ok=True)
        self.temp = tempfile.TemporaryDirectory(dir=ROOT / '.tmp')
        self.addCleanup(self.temp.cleanup)
        self.work = Path(self.temp.name)
        self.data = json.loads(RULES.read_text(encoding='utf-8'))
        self.rules = self.data['rules']
        self.pages = sorted({rule['page'] for rule in self.rules})
        self.copies = {}
        for page in self.pages:
            copy = self.work / Path(page).name
            copy.write_bytes((ROOT / page).read_bytes())
            self.copies[page] = copy

    def run_checker(self, contracts, mapping=None, rules=RULES):
        mapping = self.copies if mapping is None else mapping
        args = ['python3', '-B', str(CHECKER), str(rules), ','.join(contracts)]
        args += ['%s=%s' % (page, path) for page, path in sorted(mapping.items())]
        return subprocess.run(args, stdout=subprocess.DEVNULL, stderr=subprocess.PIPE,
                              text=True, timeout=30)

    def contract_pages(self, contract):
        return {rule['page'] for rule in self.rules if rule['contract'] == contract}

    def run_contract(self, contract, rules=RULES, pages=None):
        pages = self.contract_pages(contract) if pages is None else pages
        mapping = {page: self.copies[page] for page in pages}
        return self.run_checker([contract], mapping, rules)

    def run_table(self, data, contract='tedapi'):
        path = self.work / 'rules.json'
        pages = None
        if not isinstance(data, str):
            pages = {rule['page'] for rule in data['rules'] if isinstance(rule, dict)
                     and rule.get('contract') == contract and rule.get('page') in self.copies}
            data = json.dumps(data)
        path.write_text(data, encoding='utf-8')
        return self.run_contract(contract, path, pages or None).returncode

    def edited(self, mutate):
        data = json.loads(json.dumps(self.data))
        mutate(data)
        return data

    def restore(self, page):
        self.copies[page].write_bytes((ROOT / page).read_bytes())

    def test_public_pages_pass_every_contract(self):
        contracts = sorted(ENGINE.CONTRACTS)
        result = self.run_checker(contracts)
        self.assertEqual(result.returncode, 0, result.stderr)
        for contract in contracts:
            with self.subTest(contract=contract):
                self.assertEqual(self.run_contract(contract).returncode, 0)

    def test_rule_table_matches_the_expected_counts(self):
        rules = ENGINE.load_rules(RULES)
        self.assertEqual(len(rules), sum(ENGINE.EXPECTED.values()))
        for rule in self.rules:
            self.assertEqual(list(rule), list(ENGINE.FIELDS))

    def test_each_positional_rule_is_load_bearing(self):
        for rule in ENGINE.load_rules(RULES):
            if rule['kind'] not in ('heading', 'row', 'statement'):
                continue
            with self.subTest(contract=rule['contract'], kind=rule['kind'], value=rule['value'][:40]):
                path = self.copies[rule['page']]
                original = path.read_text(encoding='utf-8')
                if rule['kind'] == 'statement':
                    mutated, count = rule['pattern'].subn('[removed]', original)
                else:
                    lines = original.split('\n')
                    count = lines.count(rule['value'])
                    mutated = '\n'.join('[removed]' if line == rule['value'] else line
                                        for line in lines)
                self.assertGreater(count, 0)
                path.write_text(mutated, encoding='utf-8')
                self.assertNotEqual(self.run_contract(rule['contract']).returncode, 0)
                self.restore(rule['page'])

    def test_each_sectioned_rule_is_scoped_to_its_section(self):
        for rule in ENGINE.load_rules(RULES):
            if rule['section'] is None or rule['kind'] not in ('heading', 'row', 'statement'):
                continue
            with self.subTest(contract=rule['contract'], kind=rule['kind'], value=rule['value'][:40]):
                path = self.copies[rule['page']]
                original = path.read_text(encoding='utf-8')
                if rule['kind'] == 'statement':
                    moved = rule['pattern'].search(original).group(0)
                    body = rule['pattern'].sub('[moved]', original)
                else:
                    moved = rule['value']
                    body = '\n'.join('[moved]' if line == moved else line
                                     for line in original.split('\n'))
                title, rest = body.split('\n', 1)
                path.write_text(title + '\n\n' + moved + '\n' + rest, encoding='utf-8')
                self.assertNotEqual(self.run_contract(rule['contract']).returncode, 0)
                self.restore(rule['page'])

    def test_each_forbidden_rule_rejects_its_probe(self):
        for rule in ENGINE.load_rules(RULES):
            if rule['kind'] != 'forbidden':
                continue
            with self.subTest(contract=rule['contract'], page=rule['page']):
                if rule['value'].startswith('(?:https?|ftp)'):
                    probe = 'A private capture is synthetic.'
                else:
                    probe = PROBES[rule['contract']]
                self.assertTrue(rule['pattern'].search(probe))
                path = self.copies[rule['page']]
                path.write_text(path.read_text(encoding='utf-8') + '\n' + probe + '\n',
                                encoding='utf-8')
                result = self.run_contract(rule['contract'])
                self.assertEqual(result.returncode, 1)
                self.assertIn(' forbidden ', result.stderr)
                self.restore(rule['page'])

    def test_publication_rejects_non_protocol_material(self):
        digest = hashlib.sha256(b'synthetic publication fixture').hexdigest()
        probes = (
            '[fixture](https://example.invalid/specimen)',
            digest,
            '/Users/example/work/specimen',
            r'C:\Users\example\work\specimen',
            'The field was derived by disassembly.',
            'Reproduced from a firmware dump.',
        )
        pages = ((RS485, 'rs485_specification'), (TEDAPI, 'tedapi'),
                 (TESLA + 'gen3-hsc-rtu.md', 'generation'), (TESLA + 'tedapi.md', 'tedapi_landing'))
        for page, contract in pages:
            document = self.copies[page]
            original = document.read_text(encoding='utf-8')
            for probe in probes:
                with self.subTest(page=page, probe=probe):
                    document.write_text(original + '\n' + probe + '\n', encoding='utf-8')
                    result = self.run_contract(contract)
                    self.assertEqual(result.returncode, 1)
                    self.assertIn(' forbidden ', result.stderr)
            self.restore(page)

    def test_schema_and_access_vocabulary_is_permitted(self):
        path = self.copies[TEDAPI]
        with path.open('a', encoding='utf-8') as page:
            page.write('\nHTTP, service access point, installation settings, Wi-Fi configuration, '
                       'authentication, protobuf schema and SHA256_ECDSA_ASN1.\n')
        result = self.run_contract('tedapi')
        self.assertEqual(result.returncode, 0, result.stderr)

    def test_default_invocation_checks_all_pages_from_another_directory(self):
        result = subprocess.run(['python3', '-B', str(CHECKER)], cwd=self.work,
                                capture_output=True, text=True, timeout=30)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(ENGINE.pages_for(ENGINE.CONTRACTS), set(self.pages))

    def test_missing_empty_and_malformed_tables_fail_closed(self):
        missing = self.run_contract('tedapi', self.work / 'missing.json')
        self.assertNotEqual(missing.returncode, 0)
        for bad in ('', ' \n', '{', '[]', '{}', 'null', '{"version":1}',
                    '{"version":1,"version":1,"rules":[]}', '{"version":1,"rules":[]}',
                    '{"version":2,"rules":[]}', '{"version":true,"rules":[]}',
                    '{"version":1,"rules":{}}'):
            with self.subTest(table=bad):
                self.assertNotEqual(self.run_table(bad), 0)

    def test_every_rule_field_is_required_and_validated(self):
        for field in ENGINE.FIELDS:
            with self.subTest(missing=field):
                self.assertNotEqual(self.run_table(self.edited(
                    lambda data, f=field: data['rules'][0].pop(f))), 0)
        mutations = {
            'extra field': lambda d: d['rules'][0].update(note='x'),
            'duplicate key': None,
            'unknown kind': lambda d: d['rules'][0].update(kind='unknown'),
            'kind outside contract': lambda d: d['rules'][0].update(kind='heading'),
            'unknown contract': lambda d: d['rules'][0].update(contract='unknown'),
            'other known contract': lambda d: d['rules'][0].update(contract='read_acquisition'),
            'page outside the family': lambda d: d['rules'][0].update(page='protocols/other.md'),
            'section not a heading': lambda d: d['rules'][0].update(section='Scope'),
            'empty value': lambda d: d['rules'][0].update(value=''),
            'non-string value': lambda d: d['rules'][0].update(value=7),
            'empty reason': lambda d: d['rules'][0].update(reason=''),
            'padded reason': lambda d: d['rules'][0].update(reason=' why'),
            'duplicate rule': lambda d: d['rules'].append(dict(d['rules'][0])),
            'removed rule': lambda d: d['rules'].pop(),
            'rule not an object': lambda d: d['rules'].__setitem__(0, []),
        }
        for name, mutate in mutations.items():
            with self.subTest(mutation=name):
                if mutate is None:
                    text = json.dumps(self.data).replace('"kind"', '"kind": "heading", "kind"', 1)
                    self.assertNotEqual(self.run_table(text), 0)
                else:
                    self.assertNotEqual(self.run_table(self.edited(mutate)), 0)

    def test_each_kind_rejects_a_malformed_value(self):
        def first(data, contract, kind):
            return next(r for r in data['rules'] if r['contract'] == contract and r['kind'] == kind)
        cases = {
            ('tedapi', 'heading'): 'Transports and envelopes',
            ('tedapi', 'row'): 'Family/tag | Request',
            ('tedapi', 'statement'): 'The  request',
            ('tedapi', 'forbidden'): 'example|(',
        }
        for (contract, kind), value in cases.items():
            with self.subTest(kind=kind):
                data = self.edited(lambda d: first(d, contract, kind).update(value=value))
                self.assertNotEqual(self.run_table(data, contract), 0)
        data = self.edited(lambda d: first(d, 'tedapi', 'row').update(section=None))
        self.assertNotEqual(self.run_table(data, 'tedapi'), 0)

    def test_loader_rejects_bad_rules_even_when_the_counts_would_match(self):
        path = self.work / 'rules.json'
        first = self.rules[0]
        contract = first['contract']
        for kind in ('unknown', 'allowed_digest', 'source_locator'):
            with self.subTest(kind=kind):
                changed = self.edited(lambda d: d['rules'].append(dict(first, kind=kind)))
                path.write_text(json.dumps(changed), encoding='utf-8')
                with mock.patch.dict(ENGINE.EXPECTED, {(contract, kind): 1}):
                    with self.assertRaisesRegex(ENGINE.RuleError, 'unknown rule kind'):
                        ENGINE.load_rules(path)

    def test_loader_requires_both_generation_pages_even_with_matching_counts(self):
        path = self.work / 'rules.json'
        for name in (ENGINE.LEGACY, ENGINE.HSC):
            with self.subTest(page=name):
                data = self.edited(lambda d: d.update(rules=[
                    dict(rule, page=TESLA + name, value=rule['value'] + ' Alternate')
                    if rule['contract'] == 'generation' and rule['page'] != TESLA + name
                    and rule['kind'] != 'heading' else rule for rule in d['rules']]))
                for i, rule in enumerate(data['rules']):
                    if (rule['contract'], rule['kind']) == ('generation', 'heading'):
                        rule.update(page=TESLA + name, value=f'## Synthetic heading {i}')
                path.write_text(json.dumps(data), encoding='utf-8')
                with self.assertRaisesRegex(ENGINE.RuleError, 'every required contract page'):
                    ENGINE.load_rules(path)

    def test_heading_rules_require_a_real_heading(self):
        sections = {rule['section'] for rule in self.rules}
        for rule in self.rules:
            if rule['kind'] != 'heading' or rule['value'] in sections:
                continue
            with self.subTest(contract=rule['contract'], heading=rule['value']):
                path = self.copies[rule['page']]
                original = path.read_text(encoding='utf-8')
                fenced = '```text\n' + rule['value'] + '\n```'
                lines = original.split('\n')
                self.assertEqual(lines.count(rule['value']), 1)
                path.write_text('\n'.join(fenced if line == rule['value'] else line
                                          for line in lines), encoding='utf-8')
                self.assertNotEqual(self.run_contract(rule['contract']).returncode, 0)
                self.restore(rule['page'])

    def test_fence_types_hide_headings_and_close_only_on_a_matching_fence(self):
        hidden = ('~~~', '~~~~text', '```', '````', '  ```text', '   ~~~')
        for opener in hidden:
            with self.subTest(opener=opener):
                lines = [opener, '## A', opener.strip()[:3] * 2 + opener.strip()[0], '## B']
                self.assertEqual([line for _, _, line in ENGINE.headings(lines)], ['## B'])
        # A different fence character, or a shorter run, does not close the block.
        self.assertEqual(ENGINE.headings(['~~~', '```', '## A', '~~', '~~~', '## B']),
                         [(5, 2, '## B')])
        self.assertEqual(ENGINE.headings(['````', '```', '## A', '````', '## B']),
                         [(4, 2, '## B')])
        # A backtick fence cannot carry backticks in its info string; four spaces is code.
        self.assertEqual([line for _, _, line in ENGINE.headings(['``` a`b', '## A'])], ['## A'])
        self.assertEqual([line for _, _, line in ENGINE.headings(['    ```', '## A'])], ['## A'])

    def test_tilde_fenced_sections_do_not_satisfy_rules(self):
        rule = next(rule for rule in ENGINE.load_rules(RULES)
                    if rule['kind'] == 'heading' and rule['section'] is None)
        path = self.copies[rule['page']]
        lines = path.read_text(encoding='utf-8').split('\n')
        self.assertEqual(lines.count(rule['value']), 1)
        path.write_text('\n'.join('~~~\n' + line + '\n~~~' if line == rule['value'] else line
                                  for line in lines), encoding='utf-8')
        self.assertNotEqual(self.run_contract(rule['contract']).returncode, 0)

    def test_duplicate_identity_uses_each_key_field_but_not_reason(self):
        path = self.work / 'rules.json'
        first = dict(contract='generation', page=TESLA + ENGINE.LEGACY, section='## One',
                     kind='statement', value='## Synthetic', reason='Test rule identity.')
        changes = dict(contract='legacy_evse_current', page=TESLA + ENGINE.HSC,
                       section='## Two', kind='heading', value='## Different',
                       reason='A different explanation is not a distinct rule.')
        for field, value in changes.items():
            with self.subTest(field=field):
                second = dict(first, **{field: value})
                rules = [first, second]
                # Keep mandatory pages present, independently of the two rule keys.
                if field != 'page':
                    rules.append(dict(first, page=TESLA + ENGINE.HSC, value='Unique filler.'))
                expected = {}
                for rule in rules:
                    key = rule['contract'], rule['kind']
                    expected[key] = expected.get(key, 0) + 1
                path.write_text(json.dumps(dict(version=1, rules=rules)), encoding='utf-8')
                with mock.patch.object(ENGINE, 'EXPECTED', expected), mock.patch.object(
                        ENGINE, 'CONTRACTS', frozenset(c for c, _ in expected)):
                    if field == 'reason':
                        with self.assertRaisesRegex(ENGINE.RuleError, 'duplicate rule'):
                            ENGINE.load_rules(path)
                    else:
                        self.assertEqual(len(ENGINE.load_rules(path)), len(rules))

    def test_command_line_selection_fails_closed(self):
        tedapi = {TEDAPI: self.copies[TEDAPI]}
        self.assertEqual(self.run_checker(['tedapi'], tedapi).returncode, 0)
        self.assertNotEqual(self.run_checker(['unknown'], tedapi).returncode, 0)
        self.assertNotEqual(self.run_checker(['tedapi', 'tedapi'], tedapi).returncode, 0)
        self.assertNotEqual(self.run_checker(['tedapi'], {}).returncode, 0)
        extra = dict(tedapi)
        extra['protocols/tesla/gen3-hsc-rtu.md'] = self.copies['protocols/tesla/gen3-hsc-rtu.md']
        self.assertNotEqual(self.run_checker(['tedapi'], extra).returncode, 0)
        malformed = subprocess.run(['python3', '-B', str(CHECKER), str(RULES), 'tedapi',
                                    TEDAPI], capture_output=True, timeout=30)
        self.assertNotEqual(malformed.returncode, 0)
        missing = {TEDAPI: self.work / 'absent.md'}
        self.assertNotEqual(self.run_checker(['tedapi'], missing).returncode, 0)

    def test_gate_options_keep_their_contract_scope(self):
        legacy = self.copies['protocols/tesla/legacy-wall-connector-rs485.md']
        gen3 = self.copies['protocols/tesla/gen3-hsc-rtu.md']

        def gate(*args):
            return subprocess.run(['bash', str(GATE), *map(str, args)], stdout=subprocess.DEVNULL,
                                  stderr=subprocess.DEVNULL, timeout=60).returncode

        original = gen3.read_text(encoding='utf-8')
        gen3.write_text(original.replace('Each object is validated independently.', ''),
                        encoding='utf-8')
        self.assertNotEqual(gate('--check-tesla-gen3-evse-current-limit-mcp-projection', gen3), 0)
        self.assertEqual(gate('--check-tesla-gen3-evse-current-limit-wire-evidence', self.copies[TEDAPI]), 0)
        self.assertEqual(gate('--check-tesla-gen3-evse-current-limit-contract', gen3), 0)
        self.assertEqual(gate('--check-tesla-generation-contracts', legacy, gen3), 0)
        self.assertEqual(gate('--check-tesla-rs485-specification', self.copies[RS485]), 0)
        self.assertEqual(gate('--check-tesla-tedapi-contract', self.copies[TEDAPI]), 0)
        self.assertEqual(gate('--check-tesla-tedapi-landing', self.copies[TESLA + 'tedapi.md']), 0)
        self.assertNotEqual(gate('--check-tesla-generation-contracts', legacy), 0)

    def test_qualified_provisional_set_needs_no_action_time_confirmation(self):
        """A qualified explicit set or withdrawal is admitted without action-time confirmation.

        Restoring an action-time confirmation requirement fails the contract.
        Separate operator approval stays only for an agent or test on a real
        installation. The bench confirmation sentence stays a bench fact.
        """
        cases = (
            ('protocols/tesla/gen3-current-limit-operation-v1.md', 'current_limit_operation'),
            ('protocols/tesla/gen3-hsc-rtu.md', 'generation'),
            ('protocols/tesla/gen3-semreg-mapping-v1.md', 'gen3_semreg_mapping'),
        )
        blocked = (
            'still requires explicit operator confirmation at action time',
            'an ordinary live caller, including a gateway or MCP caller, is not exempt',
            'A live-device write requires explicit operator confirmation at action time',
        )
        for page, contract in cases:
            with self.subTest(page=page):
                text = self.copies[page].read_text(encoding='utf-8')
                normalized = ' '.join(text.split())
                self.assertIn('admitted without explicit operator confirmation at action time', normalized)
                self.assertIn('only for an agent or test acting on a real installation', normalized)
                for phrase in blocked:
                    self.assertNotIn(phrase, text)
                unsafe = text.replace('explicit operator confirmation at action time',
                                      'cached permission at action time')
                self.assertNotEqual(unsafe, text)
                self.copies[page].write_text(unsafe, encoding='utf-8')
                self.assertNotEqual(self.run_contract(contract).returncode, 0)
                self.restore(page)

    def test_setter_admission_and_confirmation(self):
        cases = (
            ('gen3-current-limit-operation-v1.md', 'current_limit_operation'),
            ('gen3-semreg-mapping-v1.md', 'gen3_semreg_mapping'),
            ('gen3-hsc-rtu.md', 'gen3_evse_current_limit'),
            ('gen3-read-acquisition-v1.md', 'read_acquisition'),
        )
        mutations = (
            ('operation on `24.44.3` and every later', 'operation on `24.44.4` and every later'),
            ('and every later version', 'and every listed version'),
            ('refuses an earlier or unidentified', 'admits an earlier or unidentified'),
            ('layout of the highest documented version', 'layout of the lowest documented version'),
            ('that is not above it', 'that is not below it'),
            ('`24.44.3`, `26.34.0` or `26.42.0`, that', '`24.44.3`, `26.34.1` or `26.42.0`, that'),
            ('`26.34.0` or `26.42.0`, that', '`26.34.0` or `26.42.1`, that'),
            ('With the layouts of `26.34.0`', 'With the layouts of `26.34.1`'),
            ('request has a same-tag reply', 'request has a t26 reply'),
            ('With the layout of `24.44.3` the driver requires', 'With the layout of `24.44.4` the driver requires'),
            ('`provisional_set_qualified` for', '`provisional_set_optional` for'),
            ('`provisional_readback_qualified` for', '`provisional_readback_optional` for'),
            ('for t25 to t26', 'for t25 to t25'),
            ('Only a matching t27 to t28 readback', 'Any t27 to t28 readback'),
            ('matching t27 to t28 readback', 'matching t27 to t29 readback'),
            ('readback in the same lifecycle generation', 'readback in any generation'),
        )
        for name, contract in cases:
            page = TESLA + name
            document = self.copies[page]
            original = ' '.join(document.read_text(encoding='utf-8').split())
            self.assertEqual(original.count('The driver admits the current-limit operation'), 1, page)
            for old, new in mutations:
                with self.subTest(page=page, clause=old):
                    self.assertIn(old, original)
                    text = document.read_text(encoding='utf-8')
                    pattern = re.compile(r'\s+'.join(map(re.escape, old.split())))
                    mutated = pattern.sub(new, text)
                    document.write_text(mutated, encoding='utf-8')
                    result = self.run_contract(contract)
                    self.assertEqual(result.returncode, 1, result.stderr)
                    self.assertIn(' confirms the applied state.', result.stderr)
                    self.restore(page)

    def assert_each_clause_is_pinned(self, name, contract, mutations):
        """Each (clause, replacement) pair alone must fail the page's contract."""
        page = TESLA + name
        document = self.copies[page]
        for old, new in mutations:
            with self.subTest(page=page, clause=old):
                text = document.read_text(encoding='utf-8')
                pattern = re.compile(r'\s+'.join(map(re.escape, old.split())))
                mutated, changed = pattern.subn(lambda _: new, text, count=1)
                self.assertEqual(changed, 1)
                document.write_text(mutated, encoding='utf-8')
                result = self.run_contract(contract)
                self.assertEqual(result.returncode, 1, result.stderr)
                self.restore(page)

    def test_both_pages_name_the_release_current_of_each_layout(self):
        mutations = (
            ('On `24.44.3` the configured current of a release', 'On `24.44.4` the configured current of a release'),
            ('of the latest t28 in the same lifecycle generation. On `26.42.0`',
             'of the first t28 in the same lifecycle generation. On `26.42.0`'),
            ('the latest t28 in the same lifecycle generation. On `26.42.0`',
             'the latest t28 in any lifecycle generation. On `26.42.0`'),
            ('On `26.42.0` it is', 'On `26.42.1` it is'),
            ('it is `maxOutputCurrentAmps` of', 'it is `configuredCurrentLimitAmps` of'),
            ('settings in the t5 to t6 reply', 'settings in the t27 to t28 reply'),
            ('reads before t25; the current of the t28', 'reads after t25; the current of the t28'),
            ('the current of the t28 is not used', 'the current of the t28 is used'),
        )
        for name, contract in (('gen3-semreg-mapping-v1.md', 'gen3_semreg_mapping'),
                               ('gen3-current-limit-operation-v1.md', 'current_limit_operation')):
            self.assert_each_clause_is_pinned(name, contract, mutations)

    def test_version_names_stand_for_their_layout(self):
        self.assert_each_clause_is_pinned('gen3-current-limit-operation-v1.md', 'current_limit_operation', (
            ('every version that uses that layout', 'only that version'),
            ('keeps the versions the specification names', 'covers every later version'),
            ('the specification states no behaviour', 'the specification states the same behaviour'),
            ('MID `25.2.2` follows the same rule', 'MID `25.2.2` is refused'),
        ))

    def test_lifetime_is_a_caller_parameter(self):
        self.assert_each_clause_is_pinned('gen3-current-limit-operation-v1.md', 'current_limit_operation', (
            ('as 0 to 86399 s', 'as 1 to 86399 s'),
            ('as 0 to 86399 s', 'as 0 to 900 s'),
            ('lifetime is sent with it and is not renewed', 'lifetime is sent with 900 seconds'),
            ('is sent with 900 seconds and renewed', 'is sent with 600 seconds and renewed'),
            ('renewed every 300 seconds; both', 'renewed every 600 seconds; both'),
            ('choice of the driver. The provisional timeout', 'rule of the station. The provisional timeout'),
            ('A stated lifetime of 0 is sent as 0.', 'A stated lifetime of 0 is sent as 900.'),
            ('removes the limit and sets no inhibit', 'keeps the limit and sets the inhibit'),
            ('While a limit without a stated lifetime', 'While a limit with any lifetime'),
            ('A limit with a stated lifetime is not renewed.', 'A limit with a stated lifetime is renewed.'),
        ))
        self.assert_each_clause_is_pinned('gen3-semreg-mapping-v1.md', 'gen3_semreg_mapping', (
            ('as 0 to 86399 s', 'as 0 to 900 s'),
            ('is sent with 900 seconds and renewed every 300 seconds', 'is sent once'),
            ('A limit with a stated lifetime is not renewed.', 'A limit with a stated lifetime is renewed.'),
            ('names no SemReg argument', 'names a SemReg argument'),
        ))

    def test_the_station_checks_the_value(self):
        self.assert_each_clause_is_pinned('gen3-current-limit-operation-v1.md', 'current_limit_operation', (
            ('No bound is read before a set, and', 'A bound is read before a set, and'),
            ('holds no maximum of its own', 'holds a maximum of 32 A'),
            ('For 26.34.0 and 26.42.0 the specification states', 'For every version the specification states'),
            ('9 `FAILED_PRECONDITION`', '5 `NOT_FOUND`'),
            ('It holds no non-zero stored capacity.', 'It holds a stored capacity.'),
            ('3 `INVALID_ARGUMENT`', '7 `PERMISSION_DENIED`'),
            ('above the stored capacity, or', 'below the stored capacity, or'),
            ('the timeout is above 86399', 'the timeout is above 900'),
            ('13 `INTERNAL`', '14 `UNAVAILABLE`'),
            ('It cannot queue the command.', 'It cannot read the command.'),
            ('That status goes to the caller.', 'That status is dropped.'),
            ('does not state these checks', 'states these checks'),
            ('which installation setting holds the stored capacity', 'that the setting holds the stored capacity'),
            ('refused before send. Non-integer', 'sent as 6 A. Non-integer'),
            ('No bound is read before a set; the station decides', 'The bound is read before a set; the driver decides'),
        ))
        self.assert_each_clause_is_pinned('gen3-semreg-mapping-v1.md', 'gen3_semreg_mapping', (
            ('No bound is read before a set. The station', 'A bound is read before a set. The station'),
            ('its status 9, 3 or 13 goes to the caller', 'its status stays in the driver'),
            ('No bound is read for a current of at least 6 A', 'The bound is read for a current of at least 6 A'),
        ))

    def test_release_follows_the_layout(self):
        self.assert_each_clause_is_pinned('gen3-current-limit-operation-v1.md', 'current_limit_operation', (
            ('A release ends the renewal', 'A release keeps the renewal'),
            ('With the layout of `26.34.0` the removal form', 'With the layout of `26.42.0` the removal form'),
            ('sends t25 with current 0, a timeout', 'sends t25 with current 6, a timeout'),
            ('a timeout of 0, and inhibit false', 'a timeout of 900, and inhibit false'),
            ('a timeout of 0, and inhibit false', 'a timeout of 0, and inhibit true'),
            ('with no timeout and no inhibit', 'with a timeout and no inhibit'),
            ('With the layouts of `24.44.3` and `26.42.0` no removal', 'With the layouts of `24.44.3` no removal'),
            ('configured current, a timeout of 900 seconds, and inhibit false',
             'configured current, a timeout of 0 seconds, and inhibit false'),
            ('no release t25 is sent and no release is confirmed', 'a release t25 is sent and the release is confirmed'),
            ('The renewal ends, and the limit', 'The renewal continues, and the limit'),
            ('runs out by itself', 'stays'),
            ('and not for other versions', 'and for other versions'),
            ('matching t28 in the same lifecycle generation. The release', 'same-tag reply. The release'),
            ('it is the matching reply of the removal form of a release', 'it confirms nothing'),
        ))
        self.assert_each_clause_is_pinned('gen3-semreg-mapping-v1.md', 'gen3_semreg_mapping', (
            ('A release ends the renewal', 'A release keeps the renewal'),
            ('current 0, a timeout of 0, inhibit false', 'the configured current'),
            ('The renewal ends, and the limit', 'The renewal continues, and the limit'),
            ('is still a set, not a release', 'is a release'),
        ))

    def test_stored_maximum_current_write_is_pinned(self):
        self.assert_each_clause_is_pinned('gen3-current-limit-operation-v1.md', 'current_limit_operation', (
            ('four settings members `maxOutputCurrentAmps`', 'one settings member `maxOutputCurrentAmps`'),
            ('`gmiMode`, `country` and', '`country` and'),
            ('`country` and `thirdPartyVehicleMode` (TEDAPI', '`thirdPartyVehicleMode` (TEDAPI'),
            ('and `thirdPartyVehicleMode` (TEDAPI', '(TEDAPI'),
            ('The t5 to t6 read returns', 'The t27 to t28 read returns'),
            ('keeps the other three values', 'clears the other three values'),
            ('The t7 request carries all four members', 'The t7 request carries the current alone'),
            ('The answer of the station is the result', 'The sent value is the result'),
            ('the station accepts and returns 20 and 32', 'the station accepts 6 to 32'),
            ('holds none of its own', 'holds 32 A'),
            ('does not state the effect of omitted members', 'states that omitted members are kept'),
            ('while settings are already stored is not specified', 'while settings are already stored is specified'),
            ('gives nothing to replace, and no t7 is sent', 'is replaced by defaults, and t7 is sent'),
            ('neither for 24.44.3', 'also for 24.44.3'),
            ('use one lifecycle generation', 'may use two lifecycle generations'),
            ('It is never retried and never renewed.', 'It is retried until it succeeds.'),
        ))
        self.assert_each_clause_is_pinned('gen3-semreg-mapping-v1.md', 'gen3_semreg_mapping', (
            ('reads the four settings members', 'reads the current'),
            ('sends all four, and', 'sends the current, and'),
            ('the answer of the station is the result', 'the sent value is the result'),
            ('does not state the effect of omitted members', 'states that omitted members are kept'),
        ))

    def test_charging_power_mapping_is_pinned(self):
        self.assert_each_clause_is_pinned('gen3-semreg-mapping-v1.md', 'gen3_semreg_mapping', (
            ('`WCVitals.instantaneousPowerWatts`', '`WCVitals.instantaneousLineCurrent`'),
            ('(field 22,', '(field 24,'),
            ('to `evse.ac.total_active_power`', 'to `evse.ac.active_power`'),
            ('on the charger resource', 'on the connector resource'),
            ('in watts, positive', 'in kilowatts, positive'),
            ('flows into the vehicle', 'flows out of the vehicle'),
            ('whose absence means no value', 'whose absence means zero'),
            ('without the member takes the value away', 'without the member keeps the value'),
            ('is never published as 0', 'is published as 0'),
            ('stays native because the message names no phase', 'is mapped to the first phase'),
        ))

    def test_supply_operation_is_pinned(self):
        self.assert_each_clause_is_pinned('gen3-semreg-mapping-v1.md', 'gen3_semreg_mapping', (
            ('`evse.operation.set_supply`, with', '`evse.operation.set_enable`, with'),
            ('`evse.capability.set_supply` on', '`evse.capability.set_enable` on'),
            ('on `evse.service.evse` and', 'on `evse.service.connector` and'),
            ('the argument `evse.status.supply`.', 'the argument `evse.status.connection`.'),
            ('and the version admission of', 'and no admission of'),
            ('including 0 A, is refused before send', 'including 0 A, is sent'),
            ('no station current is known before the send', 'the station current is read first'),
            ('runs out with the timeout of its last t25', 'stays until it is released'),
            ('`evse.status.supply.disabled` sends the pause', '`evse.status.supply.disabled` sends the release'),
            ('sends the set of this current in whole amperes, rounded down',
             'sends the set of this current in whole amperes, rounded up'),
            ('without a current sends the release', 'without a current sends the pause'),
            ('`evse.limit.charging_enabled_until` gives', '`evse.limit.discharging_enabled_until` gives'),
            ('the driver sends the pause. A pause', 'the driver sends the release. A pause'),
            ('follows the readback, not the request', 'follows the request'),
            ('A t28 that reports an inhibit reads `disabled`', 'A t28 that reports an inhibit reads `charging_enabled`'),
            ('reports no pause, and later reads', 'reports a pause, and later reads'),
        ))


if __name__ == '__main__':
    unittest.main()

#!/usr/bin/env python3
"""Self-check for table_row.py: python3 -m unittest scripts/test_table_row.py"""

import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

SCRIPT = Path(__file__).resolve().parent / "table_row.py"


class TableRowTest(unittest.TestCase):
    def setUp(self):
        self.tmp = Path(tempfile.mkdtemp())
        (self.tmp / "scripts").mkdir()
        shutil.copy(SCRIPT, self.tmp / "scripts")
        (self.tmp / "README.md").write_text(
            "<!-- table:byok -->\n\n"
            "| Provider | Base URL | Tier | Get key |\n"
            "| --- | --- | --- | --- |\n",
            encoding="utf-8",
        )

    def tearDown(self):
        shutil.rmtree(self.tmp)

    def run_script(self, *args):
        subprocess.run([sys.executable, "scripts/table_row.py", *args], cwd=self.tmp, check=True)
        return (self.tmp / "README.md").read_text(encoding="utf-8")

    def test_newest_row_goes_first_and_pipes_escaped(self):
        self.run_script("add", "--table", "byok", "--cell", "Provider=A", "--cell", "Tier=a|b")
        text = self.run_script("add", "--table", "byok", "--cell", "Provider=B")
        self.assertLess(text.index("| B |"), text.index("| A |"))
        self.assertIn(r"a\|b", text)
        self.assertIn("| — |", text)

    def test_duplicate_updates_in_place(self):
        self.run_script("add", "--table", "byok", "--cell", "Provider=A", "--cell", "Tier=old")
        text = self.run_script("add", "--table", "byok", "--cell", "Provider=a", "--cell", "Tier=new")
        self.assertEqual(text.count("| A |") + text.count("| a |"), 1)
        self.assertIn("new", text)

    def test_get_key_shows_arrow_not_url(self):
        text = self.run_script("add", "--table", "byok", "--cell", "Provider=A", "--cell", "Get key=https://x/keys")
        self.assertIn("[→](https://x/keys)", text)
        self.assertNotIn("| https://x/keys |", text)
        blank = self.run_script("add", "--table", "byok", "--cell", "Provider=B")
        self.assertIn("| B | — | — | — |", blank)

    def test_bare_domain_gets_https(self):
        text = self.run_script("add", "--table", "byok", "--cell", "Provider=C", "--cell", "Get key=api.com.vn/keys")
        self.assertIn("[→](https://api.com.vn/keys)", text)


if __name__ == "__main__":
    unittest.main()

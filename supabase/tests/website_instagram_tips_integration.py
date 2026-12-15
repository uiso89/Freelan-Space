"""Public tip visibility and administrator permissions on disposable PostgreSQL."""
from admin_test_support import enroll_test_admins, test_claims
import subprocess
import sys
import unittest

DB = sys.argv[1]
sys.argv = sys.argv[:1]
EDITOR = '84000000-0000-4000-8000-000000000001'
VIEWER = '84000000-0000-4000-8000-000000000002'
USER = '84000000-0000-4000-8000-000000000003'


def sql(query, uid=None, role='authenticated', fails=False):
    prefix = f'set role {role}; ' if role else ''
    if uid:
        prefix += f"select set_config('request.jwt.claim.sub','{uid}',false); "
    result = subprocess.run(['psql', '-X', '-qAt', '-v', 'ON_ERROR_STOP=1', '-d', DB, '-c', test_claims(prefix) + query], capture_output=True, text=True)
    if fails:
        assert result.returncode != 0, query
    elif result.returncode:
        raise AssertionError(result.stderr)
    return (result.stdout.strip().splitlines() or [''])[-1]


class WebsiteTips(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        sql(f"insert into auth.users(id) values ('{EDITOR}'),('{VIEWER}'),('{USER}'); insert into public.admin_members(user_id,role) values ('{EDITOR}','editor'),('{VIEWER}','viewer');", role=None)
        enroll_test_admins(DB)

    def test_draft_publish_edit_delete_and_permissions(self):
        save = "select public.admin_save_website_instagram_tip(null,'Feature','Try it','https://example.com?x=1',false)"
        sql(save, role='anon', fails=True)
        sql(save, USER, fails=True)
        sql(save, VIEWER, fails=True)
        tip = sql(save, EDITOR)
        self.assertEqual(sql('select count(*) from public.website_instagram_tips()', role='anon'), '0')
        self.assertEqual(sql('select count(*) from public.admin_website_instagram_tips()', VIEWER), '1')
        sql('select * from public.admin_website_instagram_tips()', USER, fails=True)
        sql('select * from growth_internal.website_instagram_tips', EDITOR, fails=True)
        sql(f"select public.admin_save_website_instagram_tip('{tip}','Updated','Helpful','javascript:alert(1)',true)", EDITOR, fails=True)
        sql(f"select public.admin_save_website_instagram_tip('{tip}','Updated','Helpful','https://example.com',true)", EDITOR)
        self.assertEqual(sql("select title from public.website_instagram_tips()", role='anon'), 'Updated')
        sql(f"select public.admin_save_website_instagram_tip('{tip}','Updated','Helpful',null,false)", EDITOR)
        self.assertEqual(sql('select count(*) from public.website_instagram_tips()', role='anon'), '0')
        sql(f"select public.admin_delete_website_instagram_tip('{tip}')", VIEWER, fails=True)
        sql(f"select public.admin_delete_website_instagram_tip('{tip}')", EDITOR)
        self.assertEqual(sql('select count(*) from public.admin_website_instagram_tips()', EDITOR), '0')

if __name__ == '__main__':
    unittest.main(verbosity=2)

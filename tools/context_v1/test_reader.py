"""Boundary and equivalent spelling tests for the opt-in declaration reader."""
import sys
from pathlib import Path
import unittest
sys.path.insert(0,str(Path(__file__).resolve().parent))
import reader

class Reader(unittest.TestCase):
    def test_refutation(self):
        m=reader.load(reader.HERE.parent/'collectors/lh_argon2id_params_v2.py')
        for name in ('a','another'):
            raw=f'from argon2 import PasswordHasher\n{name} = PasswordHasher(time_cost=1, memory_cost=256, parallelism=1) # café\n'.encode()
            self.assertEqual(reader.collect(m,raw)['checks'],[False,False,False,True,False,False])
        self.assertIsNone(reader.collect(m,raw+b'PasswordHasher = other\n')['checks'])
        self.assertIsNone(reader.collect(m,raw+b'eval(code)\n')['checks'])

    def test_no_fallback(self):
        m=reader.load(reader.HERE.parent/'collectors/lh_argon2id_params_v2.py')
        files={'app.py':'from argon2 import PasswordHasher\nph = PasswordHasher()\n','settings.py':'T = 3\n'}
        a=reader.collect(m,target='app.py',files=files)
        self.assertIsNone(a['checks'])
        files['settings.py']='T = 4\n'
        self.assertNotEqual(a['sha256'],reader.collect(m,target='app.py',files=files)['sha256'])

    def test_tls_alias(self):
        m=reader.load(reader.HERE.parent/'collectors/lh_tls_client_verify_v2.py')
        b=b'import ssl\nctx = ssl.create_default_context(cafile=certifi.where())\n'
        end=b'ctx.wrap_socket(sock,server_hostname="a.example")\n'
        self.assertEqual(reader.collect(m,b+end)['checks'],[False,False,True])
        self.assertIsNone(reader.collect(m,b+b'alias = ctx\nalias.check_hostname=True\n'+end)['checks'])

    def test_ddl_and_binding(self):
        m=reader.load(reader.HERE.parent/'collectors/lh_sqlalchemy_binds_v2.py')
        b=b'from sqlalchemy import text\ndef get(*, key):\n    with engine.connect() as db:\n'
        self.assertEqual(reader.collect(m,b+b'        db.execute(text(f"DROP TABLE {key}"))\n')['checks'],[False])
        self.assertIsNone(reader.declarations.refute(m,b+b'        db.execute(text("SELECT id FROM t WHERE id=:key"),{"key":key})\n'))

if __name__=='__main__':
    unittest.main()

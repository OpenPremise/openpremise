# Check a cryptographic declaration in 60 seconds

Does a proposed key or TLS setting leave a classical algorithm available? OpenPremise reads the files you select and prints the policy identifier and its verdict. You can run the check on a Git diff’s affected files before deployment.

**Try a KMS signing key.** Start in the repository checkout. Build once with its pinned Rust toolchain and cached dependencies. Use CPython 3.14 for the commands below.

```sh
cargo build --locked --offline --bins
pqc() { python3 -IB tools/pqc_check.py "$@"; }
example=$(mktemp -d)
cat > "$example/key.yaml" <<'YAML'
Resources:
  SigningKey:
    Type: AWS::KMS::Key
    Properties:
      KeySpec: RSA_2048
      KeyUsage: SIGN_VERIFY
YAML
pqc kms-cfn "$example/key.yaml"       # PQC-KMS-1  DISPROVEN
sed 's/RSA_2048/ML_DSA_65/' "$example/key.yaml" > "$example/fixed.yaml"
pqc kms-cfn "$example/fixed.yaml"     # prints the judgement and its open premises
```

For an agent, pass `--json` to print the entire claim object from `claims.json`. The exit code is the same in both modes. The default profile comes from the repository’s pinned regression inputs. Pass `--profiles-dir DIR` to use profiles laid from the pack sources.

**Check your own files.** Substitute paths from your repository. Each row shows a change that turned DISPROVEN into HOLDS in a complete supported declaration during replay.

| Source and command | Declaration that failed | Passing change |
| --- | --- | --- |
| PyJWT · `pqc pyjwt app/token.py` | A direct `jwt.encode` selects `RS256`. | In a system designed for shared-secret signing, use a symmetric key and select `HS256`. Everyone able to verify with that key can also sign. |
| OpenSSL · `pqc openssl deploy/openssl.cnf` | The TLS 1.3 system-default section allows `Groups = X25519`. | Set `Groups = X25519MLKEM768`. |
| Nginx · `pqc nginx deploy/nginx.conf` | An SSL listener allows `ssl_protocols TLSv1.2 TLSv1.3;`. | Set `ssl_protocols TLSv1.3;` and keep `ssl_ecdh_curve X25519MLKEM768;`. |
| PostgreSQL · `pqc pg db/postgresql.conf db/postgresql.auto.conf db/pg_hba.conf db/client.dsn` | A TLS 1.3 server lists `ssl_groups = 'X25519'`. | Use `'X25519MLKEM768'`. The example also requires hostssl rules, an empty or comment-only auto file, and a client DSN with `sslmode=verify-full&gssencmode=disable`. |
| Node.js · `pqc node-tls client.cjs=app/connect.cjs` | A literal `tls.connect` selects `ecdhCurve: 'prime256v1'`. | Use `ecdhCurve: 'X25519MLKEM768'` with `minVersion: 'TLSv1.3'` and `rejectUnauthorized: true`. |

**Read the result.** DISPROVEN (exit 1) identifies a declaration the policy rejects. HOLDS (0) means the supplied source meets that policy within the reader’s supported grammar. NOT ESTABLISHED (3) prints the work needed to resolve the question, for example when a setting comes from another file or a runtime expression. Exit 2 signals a command or input error.

Lean proofs cover how the rules turn evidence into a verdict. For a deployment decision, also establish which files the service loads, which algorithms the runtime supports and what an actual connection negotiates. Run `pqc --help` for Python cryptography, MySQL and the other supported readers.

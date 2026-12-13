"""Research input adapter for the StructuredV2 predicates. No source execution."""
import argparse
import hashlib
import json
from pathlib import Path
import re
import sys

HERE = Path(__file__).resolve().parent


sys.path.insert(0, str(Path(__file__).resolve().parent))
import declarations
import project
import python_sites
import structured


def load(path):
    """CLI registry for explicitly supported profiles in this checkout."""
    from tools.collectors import (
        lh_actions_pr_pins_v2,
        lh_argon2id_params_v2,
        lh_aws_iam_read_v2,
        lh_docker_isolation_v2,
        lh_k8s_pod_secctx_v2,
        lh_k8s_rbac_reader_v2,
        lh_postgres_tenant_rls_v2,
        lh_s3_public_block_v2,
        lh_s3_tls_only_v2,
        lh_sqlalchemy_binds_v2,
        lh_terraform_kms_state_v2,
        lh_tls_client_verify_v2,
    )
    profiles = (
        lh_actions_pr_pins_v2,
        lh_argon2id_params_v2,
        lh_aws_iam_read_v2,
        lh_docker_isolation_v2,
        lh_k8s_pod_secctx_v2,
        lh_k8s_rbac_reader_v2,
        lh_postgres_tenant_rls_v2,
        lh_s3_public_block_v2,
        lh_s3_tls_only_v2,
        lh_sqlalchemy_binds_v2,
        lh_terraform_kms_state_v2,
        lh_tls_client_verify_v2,
    )
    for module in profiles:
        if Path(module.__file__).resolve() == path.resolve():
            return module
    raise ValueError("unknown structured profile")


def compact(value):
    return json.dumps(value, sort_keys=True, separators=(',', ':'), ensure_ascii=True).encode('ascii')


def digest(data):
    return hashlib.sha256(data).hexdigest()


def unique(pairs):
    result = dict(pairs)
    if len(result) != len(pairs):
        raise ValueError('duplicate JSON field')
    return result


def collect(m, raw=None, *, target=None, files=None):
    """File and project are separate promises. Never fall back from an incomplete project."""
    if files is None:
        if type(raw) is not bytes or target is not None:
            raise ValueError('expected a file')
        route = 'file'
        observation = raw
        checks = m.project(raw)
        if checks is None:
            checks = declarations.refute(m,raw)
            if checks is not None:
                route = 'declaration'
        if checks is None:
            checks = python_sites.collect(m,raw)
            if checks is not None:
                route = "inventory"
        if checks is None:
            checks = structured.collect(m,raw)
            if checks is not None:
                route = "structured"
        site = ('source:' if len(raw)<=m.MAX_BYTES else 'over-limit:') + digest(raw[:m.MAX_BYTES+1])
    else:
        if type(files) is not dict or raw is not None or type(target) is not str:
            raise ValueError('expected a project')
        observation = compact([target,files])
        route = 'project'
        checks = project.resolve(m.POLICY,target,{k:v.encode('utf-8') for k,v in files.items()},m)
        site = 'project:' + digest(observation)
    if checks is not None:
        if len(checks)!=len(m.PREDICATES) or not checks or any(type(b) is not bool for b in checks):
            raise ValueError('invalid projection')
        checks = list(checks)
    word = 'unknown' if checks is None else 'satisfies' if all(checks) else 'violates'
    fact = dict(kind=m.FACT,producer=m.PRODUCER,certificate=None,evidence=[],reason=None,status='known',
                id=m.FACT+':'+digest(compact([site])),values=dict(site=site,decision=word))
    return dict(route=route,sha256=digest(observation),checks=checks,facts=[fact])


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--kind',required=True)
    p.add_argument('--project',action='store_true',help='stdin JSON with target and files (relative paths to UTF-8 source strings)')
    args = p.parse_args()
    if not re.fullmatch('[a-z0-9-]{1,61}-v2',args.kind):
        p.error('bad pack')
    path = HERE.parent/'collectors'/('lh_'+args.kind.replace('-','_')+'.py')
    m = load(path)
    if m.KIND!=args.kind or not hasattr(m,'PREDICATES'):
        p.error('unsupported pack')
    data = sys.stdin.buffer.read(2**21+1)
    if len(data)>2**21:
        p.error('request exceeds transport limit')
    if args.project:
        obj = json.loads(data,object_pairs_hook=unique)
        if type(obj) is not dict or set(obj)!={'target','files'}:
            p.error('expected target and files')
        result = collect(m,**obj)
    else:
        result = collect(m,data)
    print(json.dumps(result,sort_keys=True))


if __name__=='__main__':
    main()

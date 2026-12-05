//! Bind a role write's object to the selected application's identity loader.
use super::{Facts, Handed, Made, Node, Sources, Status, Stop, binding_index, recognized_loader};

#[derive(Clone, Copy, PartialEq, Eq)]
pub(in crate::flask) enum Receiver {
    Identity,
    Unrelated,
    Unread,
}

pub(in crate::flask) struct RoleReceivers<'a> {
    src: Sources<'a>,
    store: Option<&'a str>,
    login_ready: bool,
}

impl<'a> RoleReceivers<'a> {
    pub(in crate::flask) fn new(
        given: &Handed<'a>,
        x: &Facts<'a>,
        app: Option<(&str, &str)>,
        login_ready: bool,
    ) -> Result<Self, Stop> {
        let src = binding_index(given, x)?;
        let mut loaders = x.of("syn.definition").iter().filter_map(|(_, d)| {
            let def = src.from_fact(x, d)?;
            let decorators = src.list(def, "decorator_list");
            if !decorators.iter().any(|&dec| recognized_loader(&src, x, dec, app)) {
                return None;
            }
            let store = (|| {
                let [dec] = decorators.as_slice() else { return None };
                if src.field(*dec, "attr") != Some("user_loader")
                    || src.ty(def) != "FunctionDef" || src.ty(src.parent(def)?) != "Module"
                {
                    return None;
                }
                let body = src.list(def, "body");
                let [ret] = body.as_slice() else { return None };
                if src.ty(*ret) != "Return" { return None }
                let args = src.node(def, "args")?;
                let params = src.list(args, "args");
                let [param] = params.as_slice() else { return None };
                let value = src.node(*ret, "value")?;
                let (store, key) = dict_lookup(&src, x, value)?;
                (src.ty(key) == "Name" && src.field(key, "id") == src.field(*param, "arg"))
                    .then_some(store)
            })();
            Some(store)
        });
        let store = if login_ready {
            let first = loaders.next().flatten();
            if loaders.next().is_none() { first } else { None }
        } else { None };
        Ok(Self { src, store, login_ready })
    }

    /// Follow the expression itself (setattr argument), its base (attribute write),
    /// or the receiver of the collection being mutated (method call).
    pub(in crate::flask) fn classify(&self, x: &Facts<'a>, fact: &'a Made) -> Receiver {
        let src = &self.src;
        let Some(node) = src.from_fact(x, fact) else { return Receiver::Unread };
        let receiver = match fact.kind.as_str() {
            "syn.reference" => src.node(node, "value"),
            "syn.call" => src.node(node, "func")
                .and_then(|method| src.node(method, "value"))
                .and_then(|collection| src.node(collection, "value")),
            "syn.call_argument" => Some(node),
            _ => None,
        };
        let Some(mut object) = receiver else { return Receiver::Unread };
        if self.fresh_plain_object(x, object, node) { return Receiver::Unrelated }
        for _ in 0..16 {
            if self.login_ready && src.root(object).and_then(|root| src.sites.get(&root)).is_some_and(|site|
                site.status == Status::Known && x.i(site, "sites") == Some(1) && x.b(site, "falls_through") == Some(false))
                && matches!(src.outside(x, object).as_deref(),
                Some("flask_login.current_user" | "flask_login.utils.current_user"))
            {
                return Receiver::Identity;
            }
            if self.store.is_some() && dict_lookup(src, x, object).is_some_and(|(id, _)| Some(id) == self.store) {
                return Receiver::Identity;
            }
            let Some(value) = src.assigned_value(x, object) else { break };
            object = value;
        }
        Receiver::Unread
    }

    fn fresh_plain_object(&self, x: &Facts<'a>, receiver: Node<'a>, use_site: Node<'a>) -> bool {
        let src = &self.src;
        (|| {
            let call = src.assigned_value(x, receiver)?;
            if src.ty(call) != "Call" || !src.list(call, "args").is_empty() || !src.list(call, "keywords").is_empty() {
                return None;
            }
            let name = src.node(call, "func")?;
            let class_site = src.sites.get(&name)?;
            if class_site.status != Status::Known || x.i(class_site, "sites") != Some(1)
                || x.b(class_site, "falls_through") != Some(false) { return None }
            let binding = x.by_id(src.binding(x, name)?)?;
            let class = src.from_fact(x, binding)?;
            if src.ty(name) != "Name" || src.ty(class) != "ClassDef" || src.ty(src.parent(class)?) != "Module"
                || !src.list(class, "bases").is_empty() || !src.list(class, "keywords").is_empty()
                || !src.list(class, "decorator_list").is_empty()
                || !src.list(class, "body").iter().all(|&st| src.ty(st) == "Pass")
            { return None }
            let assignment = src.parent(call)?;
            let function = src.parent(assignment)?;
            if src.ty(function) != "FunctionDef" { return None }
            let body = src.list(function, "body");
            let next = *body.get(body.iter().position(|&st| st == assignment)? + 1)?;
            // No intervening call, escape, or alias before this object's field is set.
            match src.ty(next) {
                "Assign" if src.list(next, "targets") == [use_site]
                    && src.node(next, "value").is_some_and(|v| src.literal(v).is_some()) => Some(()),
                "Expr" => {
                    let set = src.node(next, "value")?;
                    let args = src.list(set, "args");
                    (src.ty(set) == "Call" && args.first() == Some(&use_site)
                        && args.iter().skip(1).all(|&n| src.literal(n).is_some())).then_some(())
                }
                _ => None,
            }
        })().is_some()
    }
}

fn dict_lookup<'a>(src: &Sources<'a>, x: &Facts<'a>, n: Node<'a>) -> Option<(&'a str, Node<'a>)> {
    let (base, key) = match src.ty(n) {
        "Call" => {
            let method = src.node(n, "func")?;
            let args = src.list(n, "args");
            let [key] = args.as_slice() else { return None };
            if src.ty(method) != "Attribute" || src.field(method, "attr") != Some("get")
                || !src.list(n, "keywords").is_empty() { return None }
            (src.node(method, "value")?, *key)
        }
        "Subscript" => (src.node(n, "value")?, src.node(n, "slice")?),
        _ => return None,
    };
    let site = src.sites.get(&base)?;
    if site.status != Status::Known || x.i(site, "sites") != Some(1)
        || x.b(site, "falls_through") != Some(false) { return None }
    let binding = src.binding(x, base)?;
    let value = src.assigned_value(x, base)?;
    if src.ty(value) != "Dict" || src.ty(src.parent(src.parent(value)?)?) != "Module" { return None }
    Some((binding, key))
}

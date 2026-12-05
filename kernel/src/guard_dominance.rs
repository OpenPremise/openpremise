//! Evidence on one bound protected effect and one caller that lacks its required predicate.
//! Classify each step on that caller, in invocation order. A step describes every path through
//! the component on that input. Failure of a component's own positive check supplies no reach witness.

/// Behavior before the selected protected effect on this path.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum Step {
    /// A reached terminal denial, before any protected effect on this path.
    Deny,
    /// The same caller continues to the same next component.
    Forward,
    /// All alternatives either deny or delegate to the next component. Delegation is unproved.
    DenyOrForward,
    /// The invoked binding, target or control flow is open.
    Unresolved,
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum Outcome {
    Denied,
    Reaches,
    Unread,
}

/// Compose a chain on one registered entry. The terminal outcome concerns the view or effect
/// when the preceding steps all delegate. An unresolved component can replace the downstream
/// callable. An earlier resolved denial makes later steps unreachable.
pub fn chain(steps: impl IntoIterator<Item = Step>, terminal: Outcome) -> Outcome {
    let mut delegation_certain = true;
    for step in steps {
        match step {
            Step::Deny => return Outcome::Denied,
            Step::Forward => {}
            Step::DenyOrForward => delegation_certain = false,
            Step::Unresolved => return Outcome::Unread,
        }
    }
    match terminal {
        Outcome::Reaches if !delegation_certain => Outcome::Unread,
        other => other,
    }
}

/// A conditional denial can support the positive conclusion only when the
/// named premise changes the end-to-end result. This never constructs a
/// conditional reach witness or inspects a continuation after a known denial.
pub fn denial_under_premise(
    steps: impl Iterator<Item = (Step, Step)> + Clone,
    terminal: Outcome,
) -> (Outcome, bool) {
    let observed = chain(steps.clone().map(|(direct, _)| direct), terminal);
    if observed == Outcome::Unread
        && chain(steps.map(|(_, assumed)| assumed), terminal) == Outcome::Denied
    {
        (Outcome::Denied, true)
    } else {
        (observed, false)
    }
}

/// Compare resolved identities. The caller supplies an identity for the specific relation
/// being checked, such as a credential flow or a target application.
pub fn same_binding<T: Eq + ?Sized>(left: Option<&T>, right: Option<&T>) -> bool {
    matches!((left, right), (Some(a), Some(b)) if a == b)
}

/// A second setup counts only when it is a distinct reached execution on the same bound target.
/// Execution identities must distinguish invocations, even at the same source site.
pub fn repeated_on_target<E: Eq, T: Eq>(one: Option<(&E, &T)>, two: Option<(&E, &T)>) -> bool {
    matches!((one, two), (Some((a, x)), Some((b, y))) if a != b && same_binding(Some(x), Some(y)))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_delegating_guard_preserves_a_later_denial() {
        assert_eq!(
            chain([Step::Forward, Step::Deny], Outcome::Reaches),
            Outcome::Denied
        );
        assert_eq!(chain([Step::Forward], Outcome::Reaches), Outcome::Reaches);
        assert_eq!(chain([Step::Deny], Outcome::Unread), Outcome::Denied);
    }

    #[test]
    fn missing_delegation_or_a_dead_denial_supplies_no_decision() {
        assert_eq!(
            chain([Step::DenyOrForward], Outcome::Reaches),
            Outcome::Unread
        );
        assert_eq!(
            chain([Step::DenyOrForward], Outcome::Denied),
            Outcome::Denied
        );
        assert_eq!(
            chain([Step::Unresolved, Step::Deny], Outcome::Denied),
            Outcome::Unread
        );
        assert_eq!(
            chain([Step::Deny, Step::Unresolved], Outcome::Reaches),
            Outcome::Denied
        );
    }

    #[test]
    fn outer_denial_closes_before_an_opaque_inner_wrapper() {
        let opaque = (Step::Unresolved, Step::Unresolved);
        let known = (Step::Deny, Step::Deny);
        let conditional = (Step::Unresolved, Step::Deny);
        assert_eq!(
            denial_under_premise([known, opaque].into_iter(), Outcome::Reaches),
            (Outcome::Denied, false)
        );
        assert_eq!(
            denial_under_premise([opaque, known].into_iter(), Outcome::Reaches),
            (Outcome::Unread, false)
        );
        assert_eq!(
            denial_under_premise([conditional, opaque].into_iter(), Outcome::Reaches),
            (Outcome::Denied, true)
        );
    }

    #[test]
    fn multiplicity_needs_distinct_executions_on_the_same_app() {
        let first = Some((&1, &"app"));
        assert!(repeated_on_target(first, Some((&2, &"app"))));
        assert!(!repeated_on_target(first, first));
        assert!(!repeated_on_target(first, Some((&2, &"other"))));
        assert!(!repeated_on_target(first, None));
    }
}

//! Express's bounded source profile. Only a declared Express application that the supplied
//! source constructs is a root. Unsupported execution, registration or path matching is unread.
mod guard;
pub(crate) mod syntax;

pub const STEPS: &[crate::trunk::step::Entry] = &[crate::trunk::step::Entry {
    name: "express_guard",
    module: "express/guard.rs",
    step: guard::make,
    reads: &[],
}];

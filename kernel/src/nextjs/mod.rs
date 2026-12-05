//! The App Router reader consumes only the explicitly submitted source inventory.
mod guard;
mod handler;

/// A JavaScript relative module specifier has an explicit directory component.
fn relative_specifier(spec: &str) -> bool {
    spec.split_once('/').is_some_and(|(first, _)| matches!(first, "." | ".."))
}


pub const STEPS: &[crate::trunk::step::Entry] = &[crate::trunk::step::Entry {
    name: "nextjs_guard",
    module: "nextjs/guard.rs",
    step: guard::make,
    reads: &[],
}];

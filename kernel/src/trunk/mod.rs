//! The trunk's own code: the load of the table of what is built (table.rs), the driver of fact-making (driver.rs) and
//! the two shared types by which it calls a step (step.rs). The entry word `facts` reaches all three, through the
//! facts entry's own work (facts.rs); the entry's declaration step (declared_form.rs), which takes a Python
//! profile's declaration in the form its customers write and gives back the made form the makers are handed; and the
//! makers of the trunk's own kind file, each language-neutral, which a half's list of steps calls in this order: the
//! declaration step's notes (decl_notes.rs: one fact of `trunk.decl_note` a note and one of `trunk.decl_default` a
//! default entry, none while the step's lists are empty, and one of `trunk.decl_mark` where the step took a leading
//! byte order mark off), the input's listing sum (input_listing.rs), what the
//! snapshot tool's walk left out (walk_left_out.rs), and the pair of the listing and the declaration handed beside it
//! (input_pair.rs), written only where the walk's fact is known and its four counts are 0.
//! Of the notes' kinds: A NULL in `other_name`, `left_out_by_pattern` or `left_out_by_cap` MEANS THE NOTE's WORD DOES
//! NOT USE THAT OPERAND, AND NEVER "NOT KNOWN"; THE MAKER NEVER WRITES A NOTE OR A DEFAULT ENTRY NOT KNOWN; a reader
//! takes an operand only after it has read the note's word.
//! The trunk kinds file's id length is the COUNTED figure (the longest kind id of the file, a colon and 64 hex
//! digits) and HAS NO ROOM: a kind added to that file whose id is longer than the longest today is refused by the
//! driver before any step until the figure is counted again.

pub mod decl_notes;
pub mod declared_form;
pub mod driver;
pub mod facts;
pub mod input_listing;
pub mod input_pair;
pub mod step;
pub mod table;
pub mod walk_left_out;

#[cfg(test)]
mod js_input_tests;

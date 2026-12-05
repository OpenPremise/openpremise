//! The vendor's table of privilege abbreviations and its summary of privileges by object kind, pinned by declared
//! major, each READ from `doc/src/sgml/ddl.sgml` of the release archives of the host's /srv/pg-archives/ (the
//! archive, its sha256 and the line of each row in the comments), never written from memory. For each major the
//! rows are pinned from its first release; every other release archive of that major was read and gives the same
//! rows (HANDBACK.md names each archive by its sha256). This group reads relations only: the kind pinned is the
//! summary's TABLE (and table-like objects) row; a letter outside it is no privilege of a table, and the reader of
//! an access list makes the list not whole (mod.rs `grants`).

use super::Grant;

/// The vendor's tables at one major.
pub struct Major {
    pub major: u32,
    /// every letter of the table of privilege abbreviations, with its privilege word
    pub letters: &'static [(char, &'static str)],
    /// the letters of every privilege of a table (the summary table's row of TABLE)
    pub table_all: &'static str,
    /// the letters PUBLIC holds by default on a table (the same row; none written as empty)
    pub table_public: &'static str,
}

impl Major {
    /// The privilege word of `c` where it is a privilege of a table at this major.
    pub fn table_word(&self, c: char) -> Option<&'static str> {
        if !self.table_all.contains(c) {
            return None;
        }
        self.letters.iter().find(|(l, _)| *l == c).map(|(_, w)| *w)
    }

    /// The letter of the privilege word `w` where it is a privilege of a table at this major.
    pub fn table_letter(&self, w: &str) -> Option<char> {
        self.letters.iter().find(|(l, x)| *x == w && self.table_all.contains(*l)).map(|(l, _)| *l)
    }

    /// The access list of a table whose `relacl` is null: every privilege of a table to the owner, by the owner, with
    /// the grant option, and each of PUBLIC's default privileges to every account, by the owner.
    pub fn table_default(&self, owner: &str) -> Vec<Grant> {
        let mut out = Vec::new();
        for c in self.table_all.chars() {
            if let Some(p) = self.table_word(c) {
                out.push(Grant { grantor: owner.to_string(), grantee: owner.to_string(), privilege: p, option: true });
            }
        }
        for c in self.table_public.chars() {
            if let Some(p) = self.table_word(c) {
                out.push(Grant { grantor: owner.to_string(), grantee: "PUBLIC".to_string(), privilege: p, option: false });
            }
        }
        out
    }
}

/// The pinned table at `major`, none where no archive of that major was read.
pub fn at(major: u32) -> Option<&'static Major> {
    MAJORS.iter().find(|m| m.major == major)
}

const MAJORS: &[Major] = &[
    // major 14: postgresql-14.0.tar.bz2 (sha256 ee2ad79126a7375e9102c4db77c4acae6ae6ffe3e082403b88826d96d927a122), doc/src/sgml/ddl.sgml; every other archive of 14 read (25 in all) gives these rows: yes
    Major {
        major: 14,
        letters: &[
            ('r', "SELECT"), // line 1947: the abbreviations table's row of SELECT
            ('a', "INSERT"), // line 1957: the abbreviations table's row of INSERT
            ('w', "UPDATE"), // line 1962: the abbreviations table's row of UPDATE
            ('d', "DELETE"), // line 1972: the abbreviations table's row of DELETE
            ('D', "TRUNCATE"), // line 1977: the abbreviations table's row of TRUNCATE
            ('x', "REFERENCES"), // line 1982: the abbreviations table's row of REFERENCES
            ('t', "TRIGGER"), // line 1987: the abbreviations table's row of TRIGGER
            ('C', "CREATE"), // line 1992: the abbreviations table's row of CREATE
            ('c', "CONNECT"), // line 2001: the abbreviations table's row of CONNECT
            ('T', "TEMPORARY"), // line 2006: the abbreviations table's row of TEMPORARY
            ('X', "EXECUTE"), // line 2011: the abbreviations table's row of EXECUTE
            ('U', "USAGE"), // line 2016: the abbreviations table's row of USAGE
        ],
        // line 2111: the summary table's row of TABLE (and table-like objects): every privilege, and PUBLIC's default ("none")
        table_all: "arwdDxt",
        table_public: "",
    },
    // major 15: postgresql-15.0.tar.bz2 (sha256 72ec74f4a7c16e684f43ea42e215497fcd4c55d028a68fb72e99e61ff40da4d6), doc/src/sgml/ddl.sgml; every other archive of 15 read (20 in all) gives these rows: yes
    Major {
        major: 15,
        letters: &[
            ('r', "SELECT"), // line 2042: the abbreviations table's row of SELECT
            ('a', "INSERT"), // line 2052: the abbreviations table's row of INSERT
            ('w', "UPDATE"), // line 2057: the abbreviations table's row of UPDATE
            ('d', "DELETE"), // line 2067: the abbreviations table's row of DELETE
            ('D', "TRUNCATE"), // line 2072: the abbreviations table's row of TRUNCATE
            ('x', "REFERENCES"), // line 2077: the abbreviations table's row of REFERENCES
            ('t', "TRIGGER"), // line 2082: the abbreviations table's row of TRIGGER
            ('C', "CREATE"), // line 2087: the abbreviations table's row of CREATE
            ('c', "CONNECT"), // line 2096: the abbreviations table's row of CONNECT
            ('T', "TEMPORARY"), // line 2101: the abbreviations table's row of TEMPORARY
            ('X', "EXECUTE"), // line 2106: the abbreviations table's row of EXECUTE
            ('U', "USAGE"), // line 2111: the abbreviations table's row of USAGE
            ('s', "SET"), // line 2124: the abbreviations table's row of SET
            ('A', "ALTER SYSTEM"), // line 2129: the abbreviations table's row of ALTER SYSTEM
        ],
        // line 2222: the summary table's row of TABLE (and table-like objects): every privilege, and PUBLIC's default ("none")
        table_all: "arwdDxt",
        table_public: "",
    },
    // major 16: postgresql-16.0.tar.bz2 (sha256 df9e823eb22330444e1d48e52cc65135a652a6fdb3ce325e3f08549339f51b99), doc/src/sgml/ddl.sgml; every other archive of 16 read (16 in all) gives these rows: yes
    Major {
        major: 16,
        letters: &[
            ('r', "SELECT"), // line 2070: the abbreviations table's row of SELECT
            ('a', "INSERT"), // line 2080: the abbreviations table's row of INSERT
            ('w', "UPDATE"), // line 2085: the abbreviations table's row of UPDATE
            ('d', "DELETE"), // line 2095: the abbreviations table's row of DELETE
            ('D', "TRUNCATE"), // line 2100: the abbreviations table's row of TRUNCATE
            ('x', "REFERENCES"), // line 2105: the abbreviations table's row of REFERENCES
            ('t', "TRIGGER"), // line 2110: the abbreviations table's row of TRIGGER
            ('C', "CREATE"), // line 2115: the abbreviations table's row of CREATE
            ('c', "CONNECT"), // line 2124: the abbreviations table's row of CONNECT
            ('T', "TEMPORARY"), // line 2129: the abbreviations table's row of TEMPORARY
            ('X', "EXECUTE"), // line 2134: the abbreviations table's row of EXECUTE
            ('U', "USAGE"), // line 2139: the abbreviations table's row of USAGE
            ('s', "SET"), // line 2152: the abbreviations table's row of SET
            ('A', "ALTER SYSTEM"), // line 2157: the abbreviations table's row of ALTER SYSTEM
        ],
        // line 2250: the summary table's row of TABLE (and table-like objects): every privilege, and PUBLIC's default ("none")
        table_all: "arwdDxt",
        table_public: "",
    },
    // major 17: postgresql-17.0.tar.bz2 (sha256 7e276131c0fdd6b62588dbad9b3bb24b8c3498d5009328dba59af16e819109de), doc/src/sgml/ddl.sgml; every other archive of 17 read (13 in all) gives these rows: yes
    Major {
        major: 17,
        letters: &[
            ('r', "SELECT"), // line 2205: the abbreviations table's row of SELECT
            ('a', "INSERT"), // line 2215: the abbreviations table's row of INSERT
            ('w', "UPDATE"), // line 2220: the abbreviations table's row of UPDATE
            ('d', "DELETE"), // line 2230: the abbreviations table's row of DELETE
            ('D', "TRUNCATE"), // line 2235: the abbreviations table's row of TRUNCATE
            ('x', "REFERENCES"), // line 2240: the abbreviations table's row of REFERENCES
            ('t', "TRIGGER"), // line 2245: the abbreviations table's row of TRIGGER
            ('C', "CREATE"), // line 2250: the abbreviations table's row of CREATE
            ('c', "CONNECT"), // line 2259: the abbreviations table's row of CONNECT
            ('T', "TEMPORARY"), // line 2264: the abbreviations table's row of TEMPORARY
            ('X', "EXECUTE"), // line 2269: the abbreviations table's row of EXECUTE
            ('U', "USAGE"), // line 2274: the abbreviations table's row of USAGE
            ('s', "SET"), // line 2287: the abbreviations table's row of SET
            ('A', "ALTER SYSTEM"), // line 2292: the abbreviations table's row of ALTER SYSTEM
            ('m', "MAINTAIN"), // line 2297: the abbreviations table's row of MAINTAIN
        ],
        // line 2390: the summary table's row of TABLE (and table-like objects): every privilege, and PUBLIC's default ("none")
        table_all: "arwdDxtm",
        table_public: "",
    },
    // major 18: postgresql-18.0.tar.bz2 (sha256 0d5b903b1e5fe361bca7aa9507519933773eb34266b1357c4e7780fdee6d6078), doc/src/sgml/ddl.sgml; every other archive of 18 read (7 in all) gives these rows: yes
    Major {
        major: 18,
        letters: &[
            ('r', "SELECT"), // line 2300: the abbreviations table's row of SELECT
            ('a', "INSERT"), // line 2310: the abbreviations table's row of INSERT
            ('w', "UPDATE"), // line 2315: the abbreviations table's row of UPDATE
            ('d', "DELETE"), // line 2325: the abbreviations table's row of DELETE
            ('D', "TRUNCATE"), // line 2330: the abbreviations table's row of TRUNCATE
            ('x', "REFERENCES"), // line 2335: the abbreviations table's row of REFERENCES
            ('t', "TRIGGER"), // line 2340: the abbreviations table's row of TRIGGER
            ('C', "CREATE"), // line 2345: the abbreviations table's row of CREATE
            ('c', "CONNECT"), // line 2354: the abbreviations table's row of CONNECT
            ('T', "TEMPORARY"), // line 2359: the abbreviations table's row of TEMPORARY
            ('X', "EXECUTE"), // line 2364: the abbreviations table's row of EXECUTE
            ('U', "USAGE"), // line 2369: the abbreviations table's row of USAGE
            ('s', "SET"), // line 2382: the abbreviations table's row of SET
            ('A', "ALTER SYSTEM"), // line 2387: the abbreviations table's row of ALTER SYSTEM
            ('m', "MAINTAIN"), // line 2392: the abbreviations table's row of MAINTAIN
        ],
        // line 2485: the summary table's row of TABLE (and table-like objects): every privilege, and PUBLIC's default ("none")
        table_all: "arwdDxtm",
        table_public: "",
    },
];

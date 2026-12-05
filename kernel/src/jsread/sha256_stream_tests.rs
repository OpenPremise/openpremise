//! The streaming hash held equal to the kernel's one hash: at lengths 0, 55, 56, 63, 64, 65, 119 and 120 fed in pieces
//! cut at every position (one cut and every pair of cuts, and a byte at a time), and at one of several megabytes fed
//! in pieces cut at every block edge (and one byte either side of every edge), `Hasher`'s sum equals
//! `sha256::digest` of the bytes whole. A difference is red.

use super::sha256_stream::{self, Hasher};
use crate::sha256;

/// Bytes of a given length that are not all one value.
fn bytes_of(n: usize, seed: u32) -> Vec<u8> {
    let mut x = seed.wrapping_mul(2654435761).wrapping_add(1);
    (0..n)
        .map(|_| {
            x ^= x << 13;
            x ^= x >> 17;
            x ^= x << 5;
            (x >> 24) as u8
        })
        .collect()
}

/// The sum of `data` fed in pieces that end at each of `cuts` (ascending) and at its end.
fn by_pieces(data: &[u8], cuts: &[usize]) -> [u8; 32] {
    let mut h = Hasher::new();
    let mut at = 0;
    for &c in cuts {
        h.update(&data[at..c]);
        at = c;
    }
    h.update(&data[at..]);
    h.finish()
}

const SMALL: [usize; 8] = [0, 55, 56, 63, 64, 65, 119, 120];

#[test]
fn h01_small_lengths_cut_at_every_position_sum_as_the_kernels_hash() {
    let mut cases = 0usize;
    for (k, &n) in SMALL.iter().enumerate() {
        let data = bytes_of(n, k as u32 + 1);
        let want = sha256::digest(&data);
        assert_eq!(by_pieces(&data, &[]), want, "length {n}, whole");
        cases += 1;
        for i in 0..=n {
            assert_eq!(by_pieces(&data, &[i]), want, "length {n}, cut at {i}");
            cases += 1;
            for j in i..=n {
                assert_eq!(by_pieces(&data, &[i, j]), want, "length {n}, cut at {i} and {j}");
                cases += 1;
            }
        }
        let every: Vec<usize> = (0..=n).collect();
        assert_eq!(by_pieces(&data, &every), want, "length {n}, a byte at a time");
        cases += 1;
        assert_eq!(sha256_stream::hex_of(&want), sha256::hex(&data), "length {n}: hex_of is sha256::hex");
    }
    // the empty string's sum, as FIPS 180-4's example gives it
    assert_eq!(sha256_stream::hex_of(&Hasher::new().finish()), "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855");
    println!("h01: {} lengths, {cases} cuttings sum as sha256::digest", SMALL.len());
}

#[test]
fn h02_several_megabytes_cut_at_every_block_edge_sum_as_the_kernels_hash() {
    let n = 3 * (1 << 20) + 37;
    let data = bytes_of(n, 99);
    let want = sha256::digest(&data);
    let edges: Vec<usize> = (1..=n / 64).map(|b| b * 64).collect();
    let before: Vec<usize> = edges.iter().map(|e| e - 1).collect();
    let after: Vec<usize> = edges.iter().map(|e| e + 1).filter(|&e| e <= n).collect();
    let mut cases = 0usize;
    for (name, cuts) in [("at every block edge", &edges), ("a byte before every edge", &before), ("a byte after every edge", &after)] {
        assert_eq!(by_pieces(&data, cuts), want, "{n} bytes, cut {name}");
        cases += 1;
    }
    // pieces of every length from 1 to 129 in turn, so a piece ends at every offset within a block
    let mut cuts = Vec::new();
    let (mut at, mut len) = (0usize, 1usize);
    while at + len < n {
        at += len;
        cuts.push(at);
        len = len % 129 + 1;
    }
    assert_eq!(by_pieces(&data, &cuts), want, "{n} bytes, pieces of 1 to 129 bytes");
    cases += 1;
    assert_eq!(by_pieces(&data, &[]), want, "{n} bytes, whole");
    cases += 1;
    println!("h02: {n} bytes, {cases} cuttings ({} block edges) sum as sha256::digest", edges.len());
}

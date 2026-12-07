# 217. Contains Duplicate

**Difficulty:** Easy
**Topics:** Array, Hash Table, Sorting
**Link:** https://leetcode.com/problems/contains-duplicate/

## Approach

Brute force: compare every pair `(i, j)` with `i < j` and return `true` as soon as two equal values are found.

## Complexity

- Time: O(n²)
- Space: O(1)

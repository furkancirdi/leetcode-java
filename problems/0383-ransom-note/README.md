# 383. Ransom Note

**Difficulty:** Easy
**Topics:** Hash Table, String, Counting
**Link:** https://leetcode.com/problems/ransom-note/

## Approach

Count every character of `magazine` in a hash map. Then go through `ransomNote`: if a character is missing or its count is already 0, return `false`; otherwise use it up by decrementing its count.

## Complexity

- Time: O(m + n)
- Space: O(k), where k is the number of distinct characters in `magazine`

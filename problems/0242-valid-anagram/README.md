# 242. Valid Anagram

**Difficulty:** Easy
**Topics:** Hash Table, String, Sorting
**Link:** https://leetcode.com/problems/valid-anagram/

## Approach

If the lengths differ, they cannot be anagrams. Otherwise count the characters of both strings in two hash maps in a single pass, then compare the maps.

## Complexity

- Time: O(n)
- Space: O(k), where k is the number of distinct characters

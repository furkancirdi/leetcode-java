# 1. Two Sum

**Difficulty:** Easy
**Topics:** Array, Hash Table
**Link:** https://leetcode.com/problems/two-sum/

## Approach

One pass with a hash map from value to index. For each `nums[i]`, check whether its complement `target - nums[i]` was already seen; if so, return both indices. Otherwise store `nums[i]` with its index.

## Complexity

- Time: O(n)
- Space: O(n)

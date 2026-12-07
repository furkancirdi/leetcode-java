# 1929. Concatenation of Array

**Difficulty:** Easy
**Topics:** Array, Simulation
**Link:** https://leetcode.com/problems/concatenation-of-array/

## Approach

Create an array of size `2n`. In a single pass, copy each `nums[i]` to both `ans[i]` and `ans[i + n]`.

## Complexity

- Time: O(n)
- Space: O(n) for the output array

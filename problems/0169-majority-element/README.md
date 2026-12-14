# 169. Majority Element

**Difficulty:** Easy
**Topics:** Array, Hash Table, Divide and Conquer, Sorting, Counting, Boyer–Moore Majority Vote Algorithm
**Link:** https://leetcode.com/problems/majority-element/

## Approach

Boyer–Moore voting. Keep a candidate and a counter. When the counter is 0, the current number becomes the new candidate. A number equal to the candidate adds 1, any other number subtracts 1. The majority element appears more than `n / 2` times, so it cannot be cancelled out by all the other numbers, and it is the candidate left at the end.

My first solution counted each number in a `HashMap` and returned as soon as a count went over `n / 2`. It is also O(n), but it needs O(n) extra memory, and hashing and boxing `Integer` values make it much slower in practice (about 20 ms on LeetCode).

## Complexity

- Time: O(n)
- Space: O(1)

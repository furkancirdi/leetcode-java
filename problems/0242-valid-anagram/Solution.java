// 242. Valid Anagram
// https://leetcode.com/problems/valid-anagram/

import java.util.HashMap;

class Solution {
    public boolean isAnagram(String s, String t) {

        if (s.length() != t.length()){
            return false;
        }

        HashMap<Character, Integer> map1 = new HashMap<>();
        HashMap<Character, Integer> map2 = new HashMap<>();

        for (int i = 0; i< s.length(); i++){
            map1.put(s.charAt(i),1 + map1.getOrDefault(s.charAt(i), 0));
            map2.put(t.charAt(i),1 + map2.getOrDefault(t.charAt(i), 0));
        }

        return map1.equals(map2);

    }
}

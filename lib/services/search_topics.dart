import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

class TrieNode {
  Map<String, TrieNode> children = {};
  bool isEndOfWord = false;

  TrieNode();
}

class SearchTrie {
  static TrieNode root = TrieNode();

  /// Build trie from JSON map (keys normalized to lowercase)
  static void fromJson(Map<String, dynamic> jsonMap, [TrieNode? node]) {
    node ??= root;
    jsonMap.forEach((key, value) {
      if (key == '_end') {
        node!.isEndOfWord = true;
      } else {
        final lowerKey = key.toLowerCase();
        node!.children[lowerKey] = TrieNode();
        if (value != null && value is Map<String, dynamic>) {
          fromJson(value, node.children[lowerKey]);
        }
      }
    });
  }

  /// Load trie from JSON file in assets
  static Future<SearchTrie> loadFromAsset(String path) async {
    final jsonString = await rootBundle.loadString(path);
    final Map<String, dynamic> jsonData = json.decode(jsonString);
    final trie = SearchTrie();
    SearchTrie.fromJson(jsonData);
    return trie;
  }

  /// Get all topics starting from a prefix (case-insensitive)
  static List<String> getTopics([String prefix = '']) {
    List<String> results = [];
    TrieNode? node = root;

    final normalizedPrefix = prefix.toLowerCase();

    for (var char in normalizedPrefix.split('')) {
      if (!node!.children.containsKey(char)) return results;
      node = node.children[char];
    }

    void dfs(TrieNode current, String path) {
      if (current.isEndOfWord) results.add(path);
      current.children.forEach((k, v) => dfs(v, path + k));
    }

    dfs(node!, normalizedPrefix);
    return results;
  }

  /// Get n diverse topic names based on a search keyword
  static List<String> getDiverseTopics(String keyword, int n) {
    List<String> results = [];
    TrieNode? node = root;

    final normalizedKeyword = keyword.toLowerCase();

    // Navigate to node matching keyword prefix
    for (var char in normalizedKeyword.split('')) {
      if (!node!.children.containsKey(char)) return results;
      node = node.children[char];
    }

    // BFS approach to gather topics from different branches
    final queue = <MapEntry<TrieNode, String>>[];
    queue.add(MapEntry(node!, normalizedKeyword));

    while (queue.isNotEmpty && results.length < n) {
      final current = queue.removeAt(0);
      final currentNode = current.key;
      final currentPath = current.value;

      if (currentNode.isEndOfWord && !results.contains(currentPath)) {
        results.add(currentPath);
      }

      currentNode.children.forEach((k, v) {
        queue.add(MapEntry(v, currentPath + k));
      });
    }

    return results;
  }
}

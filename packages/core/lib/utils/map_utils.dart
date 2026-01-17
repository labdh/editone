extension mapExtension on Map<dynamic, dynamic> {
  Map<dynamic, dynamic> flatten([String parentKey = '']) {
    Map<dynamic, dynamic> flattenedMap = {};

    this.forEach((key, value) {
      // Combine the current key with the parent key (if any) to form the new key.
      String newKey = parentKey.isEmpty ? '$key' : '$parentKey.$key';

      if (value is Map<dynamic, dynamic>) {
        flattenedMap.addAll(value.flatten(newKey));
      } else {
        // If the value is not a map, add it to the flattened map.
        flattenedMap[newKey] = value;
      }
    });

    return flattenedMap;
  }
}

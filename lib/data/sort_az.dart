/// A to Z, ignoring upper/lower case: "brake pads" sorts with "Brake disc".
int compareAz(String a, String b) => a.toLowerCase().compareTo(b.toLowerCase());

/// [items] sorted A to Z by [nameOf], as a new list.
List<T> sortedAz<T>(Iterable<T> items, String Function(T item) nameOf) =>
    [...items]..sort((a, b) => compareAz(nameOf(a), nameOf(b)));

/// [names] sorted A to Z, as a new list.
List<String> sortedNames(Iterable<String> names) => sortedAz(names, (n) => n);

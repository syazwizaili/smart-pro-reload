import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'in_memory_local_storage.dart';
import 'local_storage.dart';

final localStorageProvider = Provider<LocalStorage>((ref) {
  return InMemoryLocalStorage();
});

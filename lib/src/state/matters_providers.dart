import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/matters_repository.dart';

final mattersListProvider =
    FutureProvider.autoDispose<List<Matter>>((ref) async {
  return ref.watch(mattersRepositoryProvider).list();
});

final matterDetailProvider =
    FutureProvider.autoDispose.family<MatterDetail, String>((ref, id) async {
  return ref.watch(mattersRepositoryProvider).detail(id);
});

final threadProvider =
    FutureProvider.autoDispose.family<Thread, String>((ref, id) async {
  return ref.watch(mattersRepositoryProvider).messages(id);
});

final requestDetailProvider =
    FutureProvider.autoDispose.family<RequestDetail, String>((ref, rid) async {
  return ref.watch(mattersRepositoryProvider).request(rid);
});

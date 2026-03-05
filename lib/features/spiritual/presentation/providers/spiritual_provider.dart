import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/spiritual_repository.dart';
import '../../../../core/database/spiritual_reading_model.dart';

// Notifier to hold the currently selected religion
class SelectedReligionNotifier extends Notifier<String> {
  @override
  String build() => 'Islam';

  void setReligion(String religion) {
    state = religion;
  }
}

final selectedReligionProvider =
    NotifierProvider<SelectedReligionNotifier, String>(
      () => SelectedReligionNotifier(),
    );

// Future Provider to fetch readings based on selected religion
final spiritualReadingsProvider =
    FutureProvider.autoDispose<List<SpiritualReading>>((ref) async {
      final religion = ref.watch(selectedReligionProvider);
      final repo = ref.read(spiritualRepositoryProvider);
      return await repo.getSpiritualReadingsByReligion(religion);
    });

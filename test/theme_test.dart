import 'package:afreebot/app/theme/theme_mode_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  test('le theme choisi est restaure', () async {
    final first = ProviderContainer.test(
      overrides: [
        preferencesProvider.overrideWithValue(await createPreferences()),
      ],
    );
    expect(first.read(themeModeProvider), ThemeMode.system);
    await first.read(themeModeProvider.notifier).select(ThemeMode.dark);

    final second = ProviderContainer.test(
      overrides: [
        preferencesProvider.overrideWithValue(await createPreferences()),
      ],
    );
    expect(second.read(themeModeProvider), ThemeMode.dark);
  });
}

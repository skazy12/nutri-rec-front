import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/network/api_client.dart';
import 'core/storage/token_storage.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/presentation/auth_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');

  final storage = TokenStorage();
  final apiClient = ApiClient(storage);

  final repo = AuthRepository(api: apiClient.authApi, storage: storage);

  runApp(
    MultiProvider(
      providers: [
        Provider.value(value: apiClient),
        Provider.value(value: storage),
        Provider.value(value: repo),
        ChangeNotifierProvider(create: (_) => AuthProvider(repo)),
      ],
      child: const App(),
    ),
  );
}

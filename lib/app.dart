import 'package:flutter/material.dart';
import 'package:nutri_rec_front/features/recipe/presentation/recipe_detail_page.dart';
import 'features/auth/presentation/login_page.dart';
import 'features/auth/presentation/register_page.dart';
import 'features/home/home_page.dart';
import 'features/profile/presentation/profile_wizard_page.dart';


class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NutriSmart',
      debugShowCheckedModeBanner: false,
      initialRoute: LoginPage.route,
      routes: {
        LoginPage.route: (_) => const LoginPage(),
        RegisterPage.route: (_) => const RegisterPage(),
        ProfileWizardPage.route: (_) => const ProfileWizardPage(),
        HomePage.route: (_) => const HomePage(),
        RecipeDetailPage.route: (context) {
          final args = ModalRoute.of(context)!.settings.arguments as RecipeDetailPageArgs;
          return RecipeDetailPage(args: args);
        },
        
      },
    );
  }
}

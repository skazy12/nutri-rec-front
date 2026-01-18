import 'package:dio/dio.dart';
import '../config/env.dart';
import '../storage/token_storage.dart';
import '../../features/auth/data/auth_api.dart';
import '../../features/profile/data/me_profile_api.dart';
import '../../features/recommendation/data/recommendation_api.dart';
import '../../features/plan/data/plans_api.dart';
import '../../features/recipe/data/recipe_lookup_api.dart';
import '../../features/recipe/data/recipe_search_api.dart';
import '../../features/recipe/data/recipes_api.dart';
import '../../features/plan/data/plan_items_api.dart';
import '../../features/consumption/data/consumption_api.dart';

import 'auth_interceptor.dart';

class ApiClient {
  late final Dio dio;
  late final AuthApi authApi;

  // 👇 nuevos
  late final MeProfileApi meProfileApi;
  late final RecommendationApi recommendationApi;
  late final PlansApi plansApi;
  late final RecipeLookupApi recipeLookupApi;
  late final RecipeSearchApi recipeSearchApi;
  late final RecipesApi recipesApi;
  late final PlanItemsApi planItemsApi;
  late final ConsumptionApi consumptionApi;


  ApiClient(TokenStorage storage) {
    dio = Dio(BaseOptions(
      baseUrl: Env.apiBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      headers: {'Content-Type': 'application/json'},
    ));

    authApi = AuthApi(dio);

    dio.interceptors.add(AuthInterceptor(
      storage: storage,
      dio: dio,
      authApi: authApi,
    ));

    // 👇 instancias nuevas
    meProfileApi = MeProfileApi(dio);
    recommendationApi = RecommendationApi(dio);
    plansApi = PlansApi(dio);
    recipeLookupApi = RecipeLookupApi(dio);
    recipeSearchApi = RecipeSearchApi(dio);
    recipesApi = RecipesApi(dio);
    planItemsApi = PlanItemsApi(dio);
    consumptionApi = ConsumptionApi(dio);
    

  }
}
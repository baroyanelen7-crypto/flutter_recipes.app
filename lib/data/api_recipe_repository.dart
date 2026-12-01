import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/recipe.dart';
import 'recipe_repository.dart';

class ApiRecipeRepository implements RecipeRepository {
  static const String _baseUrl = 'https://dummyjson.com/recipes';

  @override
  Future<List<Recipe>> fetchRecipes() async {
    final response = await http
        .get(Uri.parse(_baseUrl))
        .timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw Exception('Սերվերի սխալ՝ ${response.statusCode}');
    }

    final Map<String, dynamic> data = jsonDecode(response.body);
    final List<dynamic> recipesJson = data['recipes'];

    return recipesJson.map((json) => Recipe.fromJson(json)).toList();
  }

  @override
  Future<Recipe> fetchRecipeById(int id) async {
    final response = await http
        .get(Uri.parse('$_baseUrl/$id'))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Չհաջողվեց բեռնել բաղադրատոմսը՝ ${response.statusCode}');
    }

    final Map<String, dynamic> data = jsonDecode(response.body);
    return Recipe.fromJson(data);
  }

  @override
  Future<List<Recipe>> searchRecipes(String query) async {
    final response = await http
        .get(Uri.parse('$_baseUrl/search?q=$query'))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Որոնման սխալ՝ ${response.statusCode}');
    }

    final Map<String, dynamic> data = jsonDecode(response.body);
    final List<dynamic> recipesJson = data['recipes'];

    return recipesJson.map((json) => Recipe.fromJson(json)).toList();
  }
}
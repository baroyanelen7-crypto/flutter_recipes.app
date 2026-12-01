import 'dart:math';
import '../models/recipe.dart';
import 'recipe_repository.dart';

class FakeRecipeRepository implements RecipeRepository {
  final List<Recipe> _recipes = [
    const Recipe(
      id: 1,
      name: 'Spaghetti Bolognese',
      cuisine: 'Italian',
      cookTimeMinutes: 30,
      difficulty: 'Medium',
      rating: 4.8,
      image: 'https://cdn.dummyjson.com/recipe-images/1.webp',
      ingredients: ['Pasta', 'Beef', 'Tomato sauce'],
      instructions: ['Boil pasta', 'Cook meat', 'Mix together'],
    ),
  ];

  @override
  Future<List<Recipe>> fetchRecipes() async {
    await Future.delayed(const Duration(seconds: 2));
    if (Random().nextInt(3) == 0) {
      throw Exception('Failed to load fake recipes');
    }
    return _recipes;
  }

  @override
  Future<Recipe> fetchRecipeById(int id) async {
    await Future.delayed(const Duration(seconds: 1));
    return _recipes.firstWhere((r) => r.id == id);
  }

  @override
  Future<List<Recipe>> searchRecipes(String query) async {
    await Future.delayed(const Duration(seconds: 1));
    return _recipes
        .where((r) => r.name.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }
}
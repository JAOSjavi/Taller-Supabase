import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/todo.dart';

class TodoService {
  static final SupabaseClient _supabase = Supabase.instance.client;

  // Obtener todas las tareas del usuario
  static Future<List<Todo>> getTodos() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return [];

    final response = await _supabase
        .from('todos')
        .select()
        .eq('user_id', user.id)
        .order('created_at', ascending: false);

    return (response as List).map((todo) => Todo.fromMap(todo)).toList();
  }

  // Crear una nueva tarea
  static Future<Todo> createTodo({
    required String title,
    required String description,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('Usuario no autenticado');

    final todo = Todo(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: user.id,
      title: title,
      description: description,
      createdAt: DateTime.now(),
    );

    final response = await _supabase
        .from('todos')
        .insert(todo.toMap())
        .select()
        .single();

    return Todo.fromMap(response);
  }

  // Marcar tarea como completada
  static Future<void> toggleTodo(String todoId, bool isCompleted) async {
    await _supabase
        .from('todos')
        .update({'is_completed': isCompleted})
        .eq('id', todoId);
  }

  // Eliminar una tarea
  static Future<void> deleteTodo(String todoId) async {
    await _supabase.from('todos').delete().eq('id', todoId);
  }

  // Obtener estadísticas
  static Future<Map<String, int>> getStats() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return {'total': 0, 'completed': 0, 'pending': 0};

    final response = await _supabase
        .from('todos')
        .select('is_completed')
        .eq('user_id', user.id);

    int total = response.length;
    int completed = response
        .where((todo) => todo['is_completed'] == true)
        .length;
    int pending = total - completed;

    return {'total': total, 'completed': completed, 'pending': pending};
  }
}

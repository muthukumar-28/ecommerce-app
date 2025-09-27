import 'dart:convert';
import 'package:bloc/bloc.dart';
import 'package:http/http.dart' as http;
import '../../utils/app_constants.dart';

/// BLoC Definition
class ListProductBloc extends Bloc<ListProductEvent, ListProductState> {
  ListProductBloc() : super(ListProductInitial()) {
    on<FetchProducts>(_onFetchProducts);
    on<FetchUsers>(_onFetchUsers);
    on<FetchComments>(_onFetchComments);
  }

  /// Fetch Products
  Future<void> _onFetchProducts(
    FetchProducts event,
    Emitter<ListProductState> emit,
  ) async {
    emit(ListProductLoading());

    try {
      final uri = Uri.parse('${AppConstants.posts}');

      final response = await http.get(
        uri,
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is List) {
          emit(ListProductLoaded(data));
        } else {
          emit(
            ListProductError('Invalid response format or no products found.'),
          );
        }
      } else {
        emit(
          ListProductError(
            'Failed to fetch products. Status: ${response.statusCode}',
          ),
        );
      }
    } catch (e) {
      emit(ListProductError('Unexpected error: ${e.toString()}'));
    }
  }

  Future<void> _onFetchUsers(
    FetchUsers event,
    Emitter<ListProductState> emit,
  ) async {
    emit(ListProductLoading());

    try {
      final uri = Uri.parse('${AppConstants.users}');

      final response = await http.get(
        uri,
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is List) {
          emit(ListUsersLoaded(data));
        } else {
          emit(
            ListProductError('Invalid response format or no products found.'),
          );
        }
      } else {
        emit(
          ListProductError(
            'Failed to fetch products. Status: ${response.statusCode}',
          ),
        );
      }
    } catch (e) {
      emit(ListProductError('Unexpected error: ${e.toString()}'));
    }
  }

  Future<void> _onFetchComments(
    FetchComments event,
    Emitter<ListProductState> emit,
  ) async {
    emit(ListProductLoading());

    try {
      final uri = Uri.parse('${AppConstants.comments}');

      final response = await http.get(
        uri,
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is List) {
          emit(ListCommentsLoaded(data));
        } else {
          emit(
            ListProductError('Invalid response format or no products found.'),
          );
        }
      } else {
        emit(
          ListProductError(
            'Failed to fetch products. Status: ${response.statusCode}',
          ),
        );
      }
    } catch (e) {
      emit(ListProductError('Unexpected error: ${e.toString()}'));
    }
  }
}

abstract class ListProductEvent {}

class FetchProducts extends ListProductEvent {
  FetchProducts();
}

class FetchUsers extends ListProductEvent {
  FetchUsers();
}

class FetchComments extends ListProductEvent {
  FetchComments();
}

abstract class ListProductState {}

class ListProductInitial extends ListProductState {}

class ListProductLoading extends ListProductState {}

class ListProductLoaded extends ListProductState {
  final List products;
  ListProductLoaded(this.products);
}

class ListUsersLoaded extends ListProductState {
  final List users;
  ListUsersLoaded(this.users);
}

class ListCommentsLoaded extends ListProductState {
  final List comments;
  ListCommentsLoaded(this.comments);
}

class ListProductError extends ListProductState {
  final String message;
  ListProductError(this.message);
}

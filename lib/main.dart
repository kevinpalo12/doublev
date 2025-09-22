import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'cubit/users_cubit.dart';
import 'pages/users_list_page.dart';
import 'repository/user_repository.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = UserRepository();

    return RepositoryProvider.value(
      value: repo,
      child: BlocProvider(
        create: (_) => UsersCubit(repo),
        child: MaterialApp(
          title: 'DoubleV',
          theme: ThemeData(primarySwatch: Colors.lightGreen, useMaterial3: true),
          home: const UsersListPage(),
        ),
      ),
    );
  }
}

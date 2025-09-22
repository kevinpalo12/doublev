import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../cubit/users_cubit.dart';

class UserDetailPage extends StatelessWidget {
  final String userId;
  const UserDetailPage({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detalle usuario')),
      body: BlocBuilder<UsersCubit, dynamic>(
        builder: (context, state) {
          if (state is UsersLoading) return const Center(child: CircularProgressIndicator());
          if (state is UsersError) return Center(child: Text(state.message));
          if (state is UsersLoaded) {
            final user = state.users.firstWhere((u) => u.id == userId);
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${user.firstName} ${user.lastName}', style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  Text('Fecha de nacimiento: ${DateFormat.yMMMMd().format(user.birthDate)}'),
                  const SizedBox(height: 12),
                  const Text('Direcciones', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Expanded(
                    child: user.addresses.isEmpty
                        ? const Text('No hay direcciones registradas')
                        : ListView.separated(
                            itemBuilder: (context, i) {
                              final a = user.addresses[i];
                              return ListTile(
                                title: Text('${a.country} - ${a.department} - ${a.city}'),
                                subtitle: a.street.isNotEmpty ? Text(a.street) : null,
                              );
                            },
                            separatorBuilder: (_, __) => const Divider(),
                            itemCount: user.addresses.length,
                          ),
                  )
                ],
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
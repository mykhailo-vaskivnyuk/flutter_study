import 'package:flutter/widgets.dart';
import 'package:flutter_app_first/my/cubits/cart_cubit.dart';
import 'package:flutter_app_first/my/cubits/storage_cubit.dart';
import 'package:flutter_app_first/my/data/cart_repository.dart';
import 'package:flutter_app_first/my/data/local_storage.dart';
import 'package:flutter_app_first/my/data/storage_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StoragePageProviders extends StatelessWidget {
  const StoragePageProviders({
    required this.prefs,
    required this.child,
    super.key,
  });

  final SharedPreferencesAsync prefs;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(
          create: (_) => StorageRepository(
            localStorage: LocalStorage(
              key: 'storageItems',
              prefs: prefs,
            ),
          ),
          dispose: (repository) => repository.dispose(),
        ),
        RepositoryProvider(
          create: (_) => CartRepository(
            localStorage: LocalStorage(
              key: 'cartItems',
              prefs: prefs,
            ),
          ),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (ctx) => StorageCubit(
              storageRepository: ctx.read<StorageRepository>(),
            ),
          ),
          BlocProvider(
            create: (ctx) => CartCubit(
              storageRepository: ctx.read<StorageRepository>(),
              cartRepository: ctx.read<CartRepository>(),
            ),
          ),
        ],
        child: child,
      ),
    );
  }
}

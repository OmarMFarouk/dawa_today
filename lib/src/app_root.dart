import 'package:dawa_today/blocs/scan_bloc/cubit.dart';
import 'package:dawa_today/screens/home.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/products_bloc/products_cubit.dart';

class AppRoot extends StatelessWidget {
  const AppRoot({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => ProductsCubit()..fetchSearches()),
        BlocProvider(create: (context) => ScanCubit()),
      ],
      child: MaterialApp(
        theme: ThemeData(fontFamily: 'Jakarta'),
        title: 'Dawa Today',
        restorationScopeId: 'Dawa Today',
        debugShowCheckedModeBanner: false,
        home: HomeScreen(),
      ),
    );
  }
}

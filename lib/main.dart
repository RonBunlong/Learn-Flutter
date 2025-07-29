import 'package:bloc_cubit/controller/counter_cubit.dart';
import 'package:bloc_cubit/page/homePage.dart';
import 'package:flutter mater';
import 'package:flutter_bloc/flutter_bloc.dart';

void main() {
  runApp(
    MyApp()
  );
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_)=>CounterCubit(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: HomePage(),
      ),
      );
    
  }
}


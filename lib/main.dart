import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

void main(List<String> args) {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          appBar: AppBar(
            title: Text('Button'),
            backgroundColor: Colors.amber,
            centerTitle: true,
          ),
          body: Center(
            child: Column(
              children: [
                SizedBox(height: 40),
                ElevatedButton(
                    onPressed: () {
                      print('click');
                    },
                    child: Text('Elevate Button',
                        style: TextStyle(
                            fontSize: 26, fontWeight: FontWeight.w600))),
                SizedBox(height: 40),
                TextButton(
                    onPressed: () {},
                    child: Text('Text Button',
                        style: TextStyle(
                            fontSize: 26, fontWeight: FontWeight.bold))),
                CupertinoButton(
                    onPressed: () {}, child: Text('Copertino Button')),
                IconButton(onPressed: () {}, icon: Icon(Icons.favorite)),
                MaterialButton(
                  onPressed: () {},
                  color: Colors.amber,
                  child: Text('Material Button'),
                ),
              ],
            ),
          ),
        ));
  }
}

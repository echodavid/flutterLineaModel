import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lab1 - Ley de Hubble - David',
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        colorScheme: ColorScheme.fromSeed(seedColor: const Color.fromARGB(255, 35, 83, 1)),
        useMaterial3: true,
      ),
      home: const MyHomePage(title: 'Ley de Hubble: v = H0 + d'),
    );
  }
}


class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  // This widget is the home page of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

  // This class is the configuration for the state. It holds the values (in this
  // case the title) provided by the parent (in this case the App widget) and
  // used by the build method of the State. Fields in a Widget subclass are
  // always marked "final".

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final TextEditingController instanceController = TextEditingController();

  String predictionResult = "";
  bool isLoading = false;

  Future<void> linearModelPredict(BuildContext context, String instancia) async {
    setState(() {
      isLoading = true;
    });
    const String serverUrl =
        'https://tensorflow-serving-b98d.onrender.com/v1/models/linear-model:predict';

    // Dividir la entrada en una lista de instancias
    List<double> instances = instancia.split(',').map((e) => double.parse(e.trim())).toList();

    final Map<String, dynamic> payload = {
      "instances": instances.map((value) => [value]).toList()
    };

    try {
      print("Enviando petición al servidor...");
      final response = await http.post(
        Uri.parse(serverUrl),
        headers: {"Content-Type": "application/json"},
        body: json.encode(payload),
      );


      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        setState(() {
          predictionResult = "Velocidad: " + jsonResponse['predictions'].map((prediction) => prediction[0].toStringAsFixed(2) + " km/s").join(", ");
        });

      } else {
        setState(() {
          predictionResult = "Error: ${response.body}";
        });

      }
    } catch (e) {
      print("Excepción: $e");
      setState(() {
        predictionResult = "Excepción: $e";
      });

    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    // This method is rerun every time setState is called, for instance as done
    // by the _incrementCounter method above.
    //
    // The Flutter framework has been optimized to make rerunning build methods
    // fast, so that you can just rebuild anything that needs updating rather
    // than having to individually change instances of widgets.
    return Scaffold(
      appBar: AppBar(
        // TRY THIS: Try changing the color here to a specific color (to
        // Colors.amber, perhaps?) and trigger a hot reload to see the AppBar
        // change color while the other colors stay the same.
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        // Here we take the value from the MyHomePage object that was created by
        // the App.build method, and use it to set our appbar title.
        title: Text(widget.title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              TextField(
                controller: instanceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Ingresa la distancia (en Mpc)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              if (isLoading)
                const CircularProgressIndicator()
              else
                Text(
                  '$predictionResult',
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {

	  final instancia = instanceController.text;
          if (instancia.isNotEmpty) {
                    linearModelPredict(context, instancia);
                    instanceController.clear();
          } else {
                    setState(() {
                      predictionResult = "Por favor ingrese una distancia.";
                    });
          }

	},
        tooltip: 'calcular velocidad',
        child: const Icon(Icons.calculate),
      ), // This trailing comma makes auto-formatting nicer for build methods.
    );
  }
}

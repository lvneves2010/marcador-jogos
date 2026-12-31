import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../anuncios.dart';
import 'dialogos.dart';
import 'vitorias.dart';

class TelaTruco extends StatefulWidget {
  const TelaTruco({super.key, this.title = 'Placar de Truco'});

  final String title;

  @override
  State<TelaTruco> createState() => _TelaTrucoState();
}

class _TelaTrucoState extends State<TelaTruco> {
  int _counter = 0;
  int _counter2 = 0;
  bool nosGanhamos = false;

  /// partidas vencidas (Nós, Eles) antes da atual, que só entra aqui no
  /// "novo jogo": assim diminuir o ponto também desfaz a vitória.
  List<int> _vitorias = [0, 0];

  static const _kVitorias = 'truco_vitorias';

  /// 0 = Nós, 1 = Eles; null se a partida não terminou.
  int? get _vencedor {
    if (_counter >= 12) return 0;
    return _counter2 >= 12 ? 1 : null;
  }

  int _vitoriasDe(int i) => _vitorias[i] + (_vencedor == i ? 1 : 0);

  @override
  void initState() {
    super.initState();
    _loadCounter();
  }

  //Loading counter value on start
  Future<void> _loadCounter() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _counter = (prefs.getInt('counter') ?? 0);
      _counter2 = (prefs.getInt('counter2') ?? 0);
      final v = prefs.getStringList(_kVitorias)?.map(int.parse).toList();
      if (v != null && v.length == 2) _vitorias = v;
    });
  }

  void _incrementCounterUs() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      if (!_partidaTerminada) {
        _counter = (prefs.getInt('counter') ?? 0) + 1;
        prefs.setInt('counter', _counter);
      }
    });
  }

  void _incrementTrucoUs() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      if (!_partidaTerminada) {
        _counter = (prefs.getInt('counter') ?? 0) + 3;
        prefs.setInt('counter', _counter);
      }
      if (_counter >= 12) {
        _counter = 12;
        prefs.setInt('counter', _counter);
        nosGanhamos = true;
      }
    });
  }

  void _decrementCounterUs() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      if (_counter > 0) {
        _counter = (prefs.getInt('counter') ?? 0) - 1;
        prefs.setInt('counter', _counter);
      }
    });
  }

  void _incrementCounterThem() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      if (!_partidaTerminada) {
        _counter2 = (prefs.getInt('counter2') ?? 0) + 1;
        prefs.setInt('counter2', _counter2);
      }
    });
  }

  void _incrementTrucoThem() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      if (!_partidaTerminada) {
        _counter2 = (prefs.getInt('counter2') ?? 0) + 3;
        prefs.setInt('counter2', _counter2);
      }
      if (_counter2 >= 12) {
        _counter2 = 12;
        prefs.setInt('counter2', _counter2);
        nosGanhamos = true;
      }
    });
  }

  void _decrementCounterThem() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      if (_counter2 > 0) {
        _counter2 = (prefs.getInt('counter2') ?? 0) - 1;
        prefs.setInt('counter2', _counter2);
      }
    });
  }

  bool get _partidaTerminada => _vencedor != null;

  Future<void> _resetCounter() async {
    // placar já zerado: um novo "novo jogo" encerra a contagem de vitórias
    if (_counter == 0 && _counter2 == 0) {
      if (_vitorias.any((v) => v > 0) &&
          await confirmar(
            context,
            'Zerar vitórias',
            'Começar a contagem de partidas do zero?',
            ok: 'Zerar',
          )) {
        final prefs = await SharedPreferences.getInstance();
        if (!mounted) return;
        setState(() => _vitorias = [0, 0]);
        prefs.setStringList(_kVitorias, ['0', '0']);
      }
      return;
    }
    // depois de uma partida terminada é uma pausa natural: pode haver anúncio
    if (_partidaTerminada) {
      Anuncios.aoTerminarPartida(_zerar);
    } else {
      _zerar();
    }
  }

  void _zerar() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      final v = _vencedor;
      if (v != null) {
        _vitorias[v]++;
        prefs.setStringList(_kVitorias, _vitorias.map((e) => '$e').toList());
      }
      _counter = 0;
      _counter2 = 0;
      prefs.setInt('counter', _counter);
      prefs.setInt('counter2', _counter2);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Spacer(),
            _Nome('Nós', vitorias: _vitoriasDe(0)),
            Text('$_counter', style: Theme.of(context).textTheme.displayLarge),
            Row(
              children: <Widget>[
                Spacer(),
                FloatingActionButton(
                  heroTag: null,
                  onPressed: _incrementCounterUs,
                  child: Icon(Icons.arrow_upward),
                ),
                FloatingActionButton(
                  heroTag: null,
                  onPressed: _incrementTrucoUs,
                  child: Text('Truco'),
                ),
                FloatingActionButton(
                  heroTag: null,
                  onPressed: _decrementCounterUs,
                  child: Icon(Icons.arrow_downward),
                ),
                Spacer(),
              ],
            ),
            Spacer(),
            _Nome('Eles', vitorias: _vitoriasDe(1)),
            Text('$_counter2', style: Theme.of(context).textTheme.displayLarge),
            Row(
              children: <Widget>[
                Spacer(),
                FloatingActionButton(
                  heroTag: null,
                  backgroundColor: Colors.red,
                  onPressed: _incrementCounterThem,
                  child: Icon(Icons.arrow_upward),
                ),
                FloatingActionButton(
                  heroTag: null,
                  backgroundColor: Colors.red,
                  onPressed: _incrementTrucoThem,
                  child: Text('Truco'),
                ),
                FloatingActionButton(
                  heroTag: null,
                  backgroundColor: Colors.red,
                  onPressed: _decrementCounterThem,
                  child: Icon(Icons.arrow_downward),
                ),
                Spacer(),
              ],
            ),
            Spacer(),
          ],
        ),
      ),
      bottomNavigationBar: const BarraInferior(),
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        backgroundColor: Colors.red,
        onPressed: _resetCounter,
        tooltip: 'novo jogo',
        child: Icon(Icons.autorenew),
      ),
    );
  }
}

class _Nome extends StatelessWidget {
  const _Nome(this.nome, {required this.vitorias});

  final String nome;
  final int vitorias;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(nome, style: const TextStyle(fontWeight: FontWeight.bold)),
        if (vitorias > 0) const SizedBox(width: 6),
        MarcadorVitorias(vitorias),
      ],
    );
  }
}

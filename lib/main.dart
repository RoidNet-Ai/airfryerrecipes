import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/recipes.dart';
import 'core/strings.dart';

import 'features/settings/settings_page.dart';
void main() => runApp(const App());

class App extends StatefulWidget {
  const App({super.key});
  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  String _lang = 'en';
  @override
  Widget build(BuildContext context) {
    final s = S(_lang);
    return MaterialApp(
      title: 'Air Fryer Recipes',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: const Color(0xFFE65100), useMaterial3: true),
      darkTheme: ThemeData(
                    // Named here, as literals: the coverage guard reads the theme's
          // source to learn which families the app draws with.
          fontFamily: 'Almarai',
          fontFamilyFallback: const ['BalooBhaijaan2', 'RoidSymbols'],
colorSchemeSeed: const Color(0xFFE65100),
          brightness: Brightness.dark,
          useMaterial3: true),
      home: Directionality(
        textDirection: s.rtl ? TextDirection.rtl : TextDirection.ltr,
        child: Home(s: s, onLang: (l) => setState(() => _lang = l)),
      ),
    );
  }
}

class Home extends StatefulWidget {
  const Home({super.key, required this.s, required this.onLang});
  final S s;
  final ValueChanged<String> onLang;
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int _tab = 0;
  String _query = '';
  String _cat = '';
  Set<String> _favs = {};

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance()
        .then((p) => setState(() => _favs = (p.getStringList('favs') ?? []).toSet()));
  }

  Future<void> _toggleFav(String id) async {
    setState(() => _favs.contains(id) ? _favs.remove(id) : _favs.add(id));
    final p = await SharedPreferences.getInstance();
    await p.setStringList('favs', _favs.toList());
  }

  void _openRecipe(Recipe r) {
    final s = widget.s;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Directionality(
        textDirection: s.rtl ? TextDirection.rtl : TextDirection.ltr,
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.85,
          builder: (context, sc) => ListView(controller: sc, padding: const EdgeInsets.all(20), children: [
            Row(children: [
              Expanded(child: Text(r.name, style: Theme.of(context).textTheme.headlineSmall)),
              IconButton(
                icon: Icon(_favs.contains(r.id) ? Icons.favorite : Icons.favorite_border,
                    color: Colors.red),
                onPressed: () { _toggleFav(r.id); Navigator.pop(context); },
              ),
            ]),
            Text('${s.cat(r.cat)} - ${r.tempF}F - ${r.minutes} ${s.t('minutes')} - ${r.servings} ${s.t('servings')}',
                style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 16),
            Text(s.t('ingredients'), style: const TextStyle(fontWeight: FontWeight.bold)),
            for (final i in r.ingredients) Padding(padding: const EdgeInsets.only(top: 4), child: Text('- $i')),
            const SizedBox(height: 16),
            Text(s.t('steps'), style: const TextStyle(fontWeight: FontWeight.bold)),
            for (var i = 0; i < r.steps.length; i++)
              Padding(padding: const EdgeInsets.only(top: 6), child: Text('${i + 1}. ${r.steps[i]}')),
            const SizedBox(height: 16),
            Text(s.t('safety'), style: Theme.of(context).textTheme.bodySmall),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final shown = recipes.where((r) =>
        (_cat.isEmpty || r.cat == _cat) &&
        (_query.isEmpty || r.name.toLowerCase().contains(_query.toLowerCase()))).toList();
    final favList = recipes.where((r) => _favs.contains(r.id)).toList();

    Widget recipeList(List<Recipe> list, {String? empty}) => ListView.builder(
          itemCount: list.length,
          itemBuilder: (context, i) {
            final r = list[i];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: ListTile(
                title: Text(r.name),
                subtitle: Text('${s.cat(r.cat)} - ${r.tempF}F - ${r.minutes} ${s.t('minutes')}'),
                trailing: Icon(_favs.contains(r.id) ? Icons.favorite : Icons.favorite_border,
                    color: _favs.contains(r.id) ? Colors.red : null),
                onTap: () => _openRecipe(r),
              ),
            );
          },
        );

    final tabs = <Widget>[
      Column(children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: TextField(
            decoration: InputDecoration(
                hintText: s.t('search'), prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(), isDense: true),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 8), children: [
            Padding(padding: const EdgeInsets.only(right: 6), child: ChoiceChip(
              label: Text(s.code == 'ar' ? 'الكل' : 'All'),
              selected: _cat.isEmpty, onSelected: (_) => setState(() => _cat = ''))),
            for (final c in categories)
              Padding(padding: const EdgeInsets.only(right: 6), child: ChoiceChip(
                label: Text(s.cat(c)), selected: _cat == c,
                onSelected: (_) => setState(() => _cat = c))),
          ]),
        ),
        Expanded(child: recipeList(shown)),
      ]),
      ListView.builder(
        itemCount: masterChart.length + 1,
        itemBuilder: (context, i) {
          if (i == 0) {
            return Padding(
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                for (final e in [(s.t('food'), 3), (s.t('temp'), 1), (s.t('time'), 1), (s.t('notes'), 3)])
                  Expanded(flex: e.$2, child: Text(e.$1, style: const TextStyle(fontWeight: FontWeight.bold))),
              ]),
            );
          }
          final r = masterChart[i - 1];
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(children: [
              Expanded(flex: 3, child: Text(r.food)),
              Expanded(child: Text('${r.tempF}')),
              Expanded(child: Text(r.minutes)),
              Expanded(flex: 3, child: Text(r.note, style: Theme.of(context).textTheme.bodySmall)),
            ]),
          );
        },
      ),
      favList.isEmpty
          ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(s.t('no_favs'))))
          : recipeList(favList),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(s.t('app_name')), actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const RoidnetSettingsPage())),
          ),
        TextButton(
          onPressed: () => widget.onLang(s.code == 'en' ? 'ar' : 'en'),
          child: Text(s.code == 'en' ? 'عربي' : 'EN', style: const TextStyle(color: Colors.white)),
        ),
      ]),
      body: tabs[_tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.restaurant_menu), label: s.t('recipes')),
          NavigationDestination(icon: const Icon(Icons.thermostat), label: s.t('chart')),
          NavigationDestination(icon: const Icon(Icons.favorite), label: s.t('favorites')),
        ],
      ),
    );
  }
}

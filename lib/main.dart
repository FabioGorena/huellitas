import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';

import 'design.dart';
import 'mascot.dart';
import 'care_list.dart';
import 'models.dart';
import 'reminders.dart';
import 'store.dart';

const _apiKey = String.fromEnvironment('FIREBASE_API_KEY');
const _appId = String.fromEnvironment('FIREBASE_APP_ID');
const _project = String.fromEnvironment('FIREBASE_PROJECT_ID');
const _sender = String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final reminders = Reminders();
  final startup = initializeServices(reminders);
  runApp(
    FutureBuilder<String?>(
      future: startup,
      builder: (context, state) {
        if (state.connectionState == ConnectionState.done) {
          return Huellitas(reminders: reminders, cloudIssue: state.data);
        }
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: agendaTheme(),
          home: const LoadingScreen(),
        );
      },
    ),
  );
}

Future<String?> initializeServices(Reminders reminders) async {
  try {
    await reminders.initialize();
  } catch (error) {
    debugPrint('Recordatorios: $error');
  }

  String? cloudIssue;
  if ([_apiKey, _appId, _project, _sender].any((value) => value.isEmpty)) {
    cloudIssue = 'Esta compilación necesita la configuración de Firebase.';
  } else {
    try {
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: _apiKey,
          appId: _appId,
          projectId: _project,
          messagingSenderId: _sender,
        ),
      );
    } catch (error) {
      debugPrint('Firebase: $error');
      cloudIssue = 'No se pudo iniciar Firebase. Revisa la configuración.';
    }
  }

  return cloudIssue;
}

class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(
    backgroundColor: lilac,
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(width: 240, height: 145, child: Hound(running: true)),
          Text(
            'Huellitas',
            style: TextStyle(
              fontSize: 32,
              letterSpacing: -1.5,
              color: pine,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    ),
  );
}

class Huellitas extends StatefulWidget {
  const Huellitas({
    super.key,
    required this.reminders,
    required this.cloudIssue,
  });
  final Reminders reminders;
  final String? cloudIssue;

  @override
  State<Huellitas> createState() => _HuellitasState();
}

class _HuellitasState extends State<Huellitas> {
  bool demo = false;

  Widget login() => SignInPage(
    cloudIssue: widget.cloudIssue,
    openDemo: () => setState(() => demo = true),
  );

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Huellitas',
    debugShowCheckedModeBanner: false,
    theme: agendaTheme(),
    locale: const Locale('es', 'BO'),
    supportedLocales: const [Locale('es', 'BO'), Locale('es')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: demo
        ? Dashboard(
            key: const ValueKey('demo'),
            reminders: widget.reminders,
            signOut: () async => setState(() => demo = false),
          )
        : widget.cloudIssue != null
        ? login()
        : StreamBuilder<User?>(
            stream: FirebaseAuth.instance.authStateChanges(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const LoadingScreen();
              }
              final user = snapshot.data;
              return user == null
                  ? login()
                  : Dashboard(
                      key: ValueKey(user.uid),
                      uid: user.uid,
                      reminders: widget.reminders,
                      signOut: FirebaseAuth.instance.signOut,
                    );
            },
          ),
  );
}

String authMessage(String code) => switch (code) {
  'invalid-email' => 'Introduce un correo válido.',
  'invalid-credential' ||
  'wrong-password' ||
  'user-not-found' => 'Revisa el correo y la contraseña.',
  'email-already-in-use' => 'Ya existe una cuenta con ese correo.',
  'weak-password' => 'Elige una contraseña más larga.',
  'network-request-failed' => 'Comprueba tu conexión a internet.',
  'too-many-requests' => 'Espera unos minutos antes de intentarlo otra vez.',
  _ => 'No se pudo completar la solicitud.',
};

class SignInPage extends StatefulWidget {
  const SignInPage({
    super.key,
    required this.cloudIssue,
    required this.openDemo,
  });
  final String? cloudIssue;
  final VoidCallback openDemo;

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final form = GlobalKey<FormState>();
  final email = TextEditingController();
  final password = TextEditingController();
  bool register = false, busy = false, revealPassword = false;
  String? notice;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit({bool reset = false}) async {
    if (busy) return;
    if (reset
        ? !email.text.contains('@')
        : !(form.currentState?.validate() ?? false)) {
      if (reset) {
        setState(
          () => notice = 'Introduce tu correo para recuperar la contraseña.',
        );
      }
      return;
    }
    setState(() {
      busy = true;
      notice = null;
    });
    try {
      final auth = FirebaseAuth.instance;
      final address = email.text.trim();
      if (reset) {
        await auth.sendPasswordResetEmail(email: address);
        if (mounted) {
          setState(() => notice = 'Revisa tu correo para recuperar el acceso.');
        }
      } else if (register) {
        await auth.createUserWithEmailAndPassword(
          email: address,
          password: password.text,
        );
      } else {
        await auth.signInWithEmailAndPassword(
          email: address,
          password: password.text,
        );
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) setState(() => notice = authMessage(error.code));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controls = Container(
      decoration: BoxDecoration(
        color: paper,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: edge),
      ),
      padding: EdgeInsets.all(MediaQuery.sizeOf(context).width < 400 ? 18 : 26),
      child: Form(
        key: form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              register ? 'Crea tu cuenta' : 'Bienvenido',
              style: const TextStyle(
                color: ink,
                fontSize: 32,
                height: 1.05,
                letterSpacing: -1.4,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              register
                  ? 'Guarda el carnet de tus mascotas.'
                  : 'Entra para ver los próximos cuidados.',
              style: const TextStyle(color: muted),
            ),
            const SizedBox(height: 24),
            if (widget.cloudIssue case final issue?)
              Text(issue)
            else ...[
              TextFormField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                decoration: const InputDecoration(
                  labelText: 'Correo electrónico',
                  prefixIcon: Icon(Icons.alternate_email),
                ),
                validator: (v) =>
                    (v ?? '').trim().contains('@') ? null : 'Correo inválido',
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: password,
                obscureText: !revealPassword,
                autofillHints: [
                  register ? AutofillHints.newPassword : AutofillHints.password,
                ],
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) {
                  if (!busy) submit();
                },
                decoration: InputDecoration(
                  labelText: 'Contraseña',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    tooltip: revealPassword
                        ? 'Ocultar contraseña'
                        : 'Mostrar contraseña',
                    icon: Icon(
                      revealPassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                    onPressed: () =>
                        setState(() => revealPassword = !revealPassword),
                  ),
                ),
                validator: (v) =>
                    (v ?? '').length >= 6 ? null : 'Al menos 6 caracteres',
              ),
              if (!register)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: busy ? null : () => submit(reset: true),
                    child: const Text('Recuperar contraseña'),
                  ),
                ),
              if (notice case final msg?)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(msg, style: const TextStyle(color: pine)),
                  ),
                ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: busy ? null : () => submit(),
                icon: Icon(busy ? Icons.pets : Icons.arrow_forward),
                label: Text(
                  busy
                      ? 'Un momento…'
                      : register
                      ? 'Crear cuenta'
                      : 'Iniciar sesión',
                ),
              ),
              TextButton(
                onPressed: busy
                    ? null
                    : () => setState(() {
                        register = !register;
                        notice = null;
                        revealPassword = false;
                      }),
                child: Text(register ? 'Ya tengo cuenta' : 'Crear una cuenta'),
              ),
            ],
            const SizedBox(height: 8),
            const Divider(color: edge, height: 1),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: busy ? null : widget.openDemo,
              icon: const Icon(Icons.explore_outlined, size: 19),
              label: const Text('Probar sin cuenta · modo local'),
            ),
          ],
        ),
      ),
    );
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) {
            final wide = box.maxWidth >= 760;
            final cover = WelcomeCover(wide: wide, running: busy);
            return Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(wide ? 32 : 16),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: wide ? 960 : 460),
                  child: AgendaReveal(
                    child: wide
                        ? IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(flex: 11, child: cover),
                                const SizedBox(width: 16),
                                Expanded(flex: 10, child: controls),
                              ],
                            ),
                          )
                        : Column(
                            children: [
                              cover,
                              const SizedBox(height: 12),
                              controls,
                            ],
                          ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

String dateLabel(BuildContext context, DateTime value) =>
    MaterialLocalizations.of(context).formatCompactDate(value);

void message(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

Future<bool> confirm(BuildContext context, String title, String detail) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(detail),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    ) ??
    false;

class Dashboard extends StatefulWidget {
  const Dashboard({
    super.key,
    this.uid,
    required this.reminders,
    required this.signOut,
  });
  final String? uid;
  final Reminders reminders;
  final Future<void> Function() signOut;

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  late final Agenda agenda = Agenda(widget.uid);
  late final Stream<List<Pet>> pets = agenda.watch().asBroadcastStream();
  late final StreamSubscription<List<Pet>> updates;
  List<Pet> latest = [];
  Future<void> scheduling = Future.value();
  bool leaving = false;
  int tab = 0;
  final search = TextEditingController();
  String query = '';

  Future<void> addCare(List<Pet> items) async {
    final selected = items.length == 1
        ? items.single
        : await showModalBottomSheet<Pet>(
            context: context,
            useSafeArea: true,
            showDragHandle: true,
            builder: (sheet) => ListView(
              shrinkWrap: true,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: Text(
                    '¿Para qué mascota?',
                    style: Theme.of(sheet).textTheme.headlineSmall,
                  ),
                ),
                for (final pet in items)
                  ListTile(
                    leading: PetAvatar(pet),
                    title: Text(pet.name),
                    subtitle: Text(pet.species),
                    onTap: () => Navigator.pop(sheet, pet),
                  ),
              ],
            ),
          );
    if (selected == null || !mounted) return;
    await showDialog<void>(
      context: context,
      builder: (_) => EntryForm(agenda, selected.id),
    );
  }

  @override
  void initState() {
    super.initState();
    updates = pets.listen((value) {
      latest = value;
      if (!leaving) schedule(value);
    }, onError: (Object _) {});
  }

  Future<void> schedule(List<Pet> items) {
    scheduling = scheduling
        .then((_) => widget.reminders.sync(items))
        .catchError((Object error) => debugPrint('Recordatorios: $error'));
    return scheduling;
  }

  @override
  void dispose() {
    search.dispose();
    unawaited(updates.cancel());
    agenda.dispose();
    super.dispose();
  }

  Future<void> leave() async {
    if (leaving) return;
    setState(() => leaving = true);
    try {
      await schedule([]);
      await widget.signOut();
    } catch (_) {
      if (mounted) {
        setState(() => leaving = false);
        message(context, 'No se pudo cerrar la sesión.');
      }
    }
  }

  Future<void> openPet(String id) => Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) =>
          PetDetails(agenda: agenda, pets: pets, initial: latest, id: id),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: const Icon(Icons.pets),
      title: const Text('Huellitas'),
      actions: [
        if (widget.reminders.supported)
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            tooltip: 'Activar recordatorios',
            onPressed: () async {
              try {
                final enabled = await widget.reminders.enable();
                if (enabled) await schedule(latest);
                if (!context.mounted) return;
                if (!enabled) {
                  message(
                    context,
                    'Puedes activar el permiso en los ajustes de Android.',
                  );
                  return;
                }
                final sample = await showDialog<bool>(
                  context: context,
                  builder: (dialog) => AlertDialog(
                    title: const Text('Recordatorios activos'),
                    content: const Text(
                      'El aviso se programa para dos días antes de la próxima dosis. Puedes probar cómo aparece en este teléfono.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialog, false),
                        child: const Text('Cerrar'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(dialog, true),
                        child: const Text('Probar aviso'),
                      ),
                    ],
                  ),
                );
                if (sample == true && mounted && !leaving) {
                  await widget.reminders.showSample();
                }
              } catch (_) {
                if (context.mounted) {
                  message(context, 'No se pudieron activar los avisos.');
                }
              }
            },
          ),
        IconButton(
          onPressed: leaving ? null : leave,
          icon: const Icon(Icons.logout),
          tooltip: widget.uid == null ? 'Salir de la prueba' : 'Cerrar sesión',
        ),
      ],
    ),
    body: StreamBuilder<List<Pet>>(
      stream: pets,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Text(
              'No se pudo cargar la agenda. Revisa la conexión y las reglas de acceso.',
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final items = [...snapshot.requireData]
          ..sort((a, b) => a.name.compareTo(b.name));
        final matches = items.where(
          (pet) => pet.name.toLowerCase().contains(query),
        );
        final today = DateUtils.dateOnly(DateTime.now());
        final events = [
          for (final pet in items)
            for (final entry in pet.entries.values)
              if (!entry.due.isBefore(today)) (pet, entry),
        ]..sort((a, b) => a.$2.due.compareTo(b.$2.due));
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
              children: [
                if (widget.uid == null)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 16),
                    child: Text(
                      'Modo local · Guardado en este dispositivo',
                      style: TextStyle(
                        color: muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                AgendaReveal(
                  key: ValueKey(tab),
                  child: AgendaCover(
                    title: tab == 0 ? 'Próximos cuidados' : 'Mis mascotas',
                    detail: tab == 0
                        ? MaterialLocalizations.of(context)
                              .formatFullDate(today)
                        : '${items.length} ${items.length == 1 ? "mascota registrada" : "mascotas registradas"}',
                  ),
                ),
                const SizedBox(height: 22),
                if (tab == 0)
                  CareList(
                    events: events,
                    today: today,
                    hasPets: items.isNotEmpty,
                    openPet: openPet,
                    addCare: () => addCare(items),
                  )
                else ...[
                  if (items.isNotEmpty) ...[
                    TextField(
                      controller: search,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        labelText: 'Buscar mascota',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: search.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Limpiar búsqueda',
                                icon: const Icon(Icons.close),
                                onPressed: () {
                                  search.clear();
                                  setState(() => query = '');
                                },
                              ),
                      ),
                      onChanged: (value) =>
                          setState(() => query = value.trim().toLowerCase()),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (items.isEmpty)
                    const AgendaEmpty(
                      icon: Icons.pets,
                      title: 'Tu primer carnet',
                      detail: 'Toca Agregar mascota para guardar su perfil y sus cuidados.',
                    ),
                  if (items.isNotEmpty && matches.isEmpty)
                    const AgendaEmpty(
                      icon: Icons.search,
                      title: 'Sin coincidencias',
                      detail: 'Prueba con otro nombre o limpia la búsqueda.',
                    ),
                  for (final pet in matches)
                    Card(
                      child: ListTile(
                        leading: PetAvatar(pet),
                        title: Text(pet.name),
                        subtitle: Text(
                          pet.breed.isEmpty
                              ? pet.species
                              : '${pet.species} · ${pet.breed}',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => openPet(pet.id),
                      ),
                    ),
                ],
              ],
            ),
          ),
        );
      },
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () =>
          showDialog<void>(context: context, builder: (_) => PetForm(agenda)),
      icon: const Icon(Icons.add),
      label: const Text('Agregar mascota'),
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: tab,
      onDestinationSelected: (value) => setState(() => tab = value),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.calendar_today_outlined),
          label: 'Inicio',
        ),
        NavigationDestination(icon: Icon(Icons.pets), label: 'Mascotas'),
      ],
    ),
  );
}

class PetAvatar extends StatelessWidget {
  const PetAvatar(this.pet, {super.key});
  final Pet pet;

  @override
  Widget build(BuildContext context) {
    final photo = pet.photo;
    return Hero(
      tag: 'portrait-${pet.id}',
      child: CircleAvatar(
        backgroundColor: pet.species == 'Gato' ? const Color(0xffffdcc2) : lime,
        backgroundImage: photo == null
            ? null
            : MemoryImage(base64Decode(photo)),
        child: photo == null ? const Icon(Icons.pets, color: pine) : null,
      ),
    );
  }
}

class PetDetails extends StatelessWidget {
  const PetDetails({
    super.key,
    required this.agenda,
    required this.pets,
    required this.initial,
    required this.id,
  });
  final Agenda agenda;
  final Stream<List<Pet>> pets;
  final List<Pet> initial;
  final String id;

  @override
  Widget build(BuildContext context) => StreamBuilder<List<Pet>>(
    stream: pets,
    initialData: initial,
    builder: (context, snapshot) {
      final pet = snapshot.data?.where((item) => item.id == id).firstOrNull;
      if (pet == null) {
        return Scaffold(
          appBar: AppBar(title: const Text('Carnet')),
          body: const Center(child: Text('La mascota ya no está disponible.')),
        );
      }
      final entries = pet.entries.entries.toList()
        ..sort((a, b) => b.value.date.compareTo(a.value.date));
      return Scaffold(
        appBar: AppBar(
          title: Text(pet.name),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Editar mascota',
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => PetForm(agenda, pet: pet),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Eliminar mascota',
              onPressed: () async {
                if (!await confirm(
                  context,
                  '¿Eliminar a ${pet.name}?',
                  'También se eliminará su historial de salud.',
                )) {
                  return;
                }
                try {
                  await agenda.deletePet(pet.id);
                  if (context.mounted) Navigator.pop(context);
                } catch (_) {
                  if (context.mounted) {
                    message(context, 'No se pudo eliminar la mascota.');
                  }
                }
              },
            ),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
              children: [
                Card(
                  color: const Color(0xffeadffc),
                  child: ListTile(
                    leading: PetAvatar(pet),
                    title: Text(pet.name),
                    subtitle: Text(
                      [
                        pet.species,
                        pet.breed,
                        pet.sex,
                        if (pet.born case final born?)
                          'Nacimiento: ${dateLabel(context, born)}',
                        if (pet.weight case final weight?) '$weight kg',
                      ].where((text) => text.isNotEmpty).join(' · '),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Carnet de salud',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                if (entries.isEmpty)
                  const AgendaEmpty(
                    icon: Icons.medical_services_outlined,
                    title: 'Carnet sin registros',
                    detail: 'Agrega una vacuna o desparasitación para empezar el historial.',
                  ),
                for (final item in entries)
                  Card(
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: Color(0xffe7efc7),
                        child: Icon(
                          Icons.medical_services_outlined,
                          color: pine,
                          size: 20,
                        ),
                      ),
                      title: Text(item.value.name),
                      subtitle: Text(
                        [
                          item.value.kind,
                          if (item.value.professional.isNotEmpty)
                            item.value.professional,
                          'Aplicada: ${dateLabel(context, item.value.date)}',
                          'Próxima: ${dateLabel(context, item.value.due)}',
                        ].join(' · '),
                      ),
                      onTap: () => showDialog<void>(
                        context: context,
                        builder: (_) => EntryForm(agenda, pet.id, item: item),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: 'Eliminar registro',
                        onPressed: () async {
                          if (!await confirm(
                            context,
                            '¿Eliminar este registro?',
                            item.value.name,
                          )) {
                            return;
                          }
                          try {
                            await agenda.saveEntry(pet.id, item.key, null);
                          } catch (_) {
                            if (context.mounted) {
                              message(
                                context,
                                'No se pudo eliminar el registro.',
                              );
                            }
                          }
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => showDialog<void>(
            context: context,
            builder: (_) => EntryForm(agenda, pet.id),
          ),
          icon: const Icon(Icons.add),
          label: const Text('Agregar cuidado'),
        ),
      );
    },
  );
}

class RecordDialog extends StatefulWidget {
  const RecordDialog({
    super.key,
    required this.title,
    required this.fields,
    required this.save,
  });
  final String title;
  final List<Widget> fields;
  final Future<bool> Function() save;

  @override
  State<RecordDialog> createState() => _RecordDialogState();
}

class _RecordDialogState extends State<RecordDialog> {
  final form = GlobalKey<FormState>();
  bool busy = false;
  String? error;

  Future<void> submit() async {
    if (busy || !(form.currentState?.validate() ?? false)) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final saved = await widget.save();
      if (mounted && saved) {
        final messenger = ScaffoldMessenger.of(context);
        Navigator.pop(context);
        messenger.showSnackBar(
          const SnackBar(
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
            content: Row(
              children: [
                Icon(Icons.check_circle, color: lime),
                SizedBox(width: 12),
                Text('Cambios guardados'),
              ],
            ),
          ),
        );
      }
    } on TimeoutException {
      if (mounted) {
        Navigator.pop(context);
        message(context, 'Cambio pendiente de confirmar con la nube.');
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => error =
              'No se pudo guardar. Revisa el acceso o el tamaño del registro.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
    title: Text(widget.title),
    content: SizedBox(
      width: 380,
      child: SingleChildScrollView(
        child: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final field in widget.fields)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: field,
                ),
              if (error case final detail?)
                Text(
                  detail,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: busy ? null : () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        onPressed: busy ? null : submit,
        child: Text(busy ? 'Guardando…' : 'Guardar'),
      ),
    ],
  );
}

String? requiredText(String? value) =>
    (value ?? '').trim().isEmpty ? 'Completa este campo' : null;

Future<DateTime?> chooseDate(
  BuildContext context,
  DateTime? value, {
  required DateTime first,
  required DateTime last,
}) {
  final initial = value ?? DateUtils.dateOnly(DateTime.now());
  return showDatePicker(
    context: context,
    initialDate: initial.isBefore(first)
        ? first
        : initial.isAfter(last)
        ? last
        : initial,
    firstDate: first,
    lastDate: last,
  );
}

class PetForm extends StatefulWidget {
  const PetForm(this.agenda, {super.key, this.pet});
  final Agenda agenda;
  final Pet? pet;

  @override
  State<PetForm> createState() => _PetFormState();
}

class _PetFormState extends State<PetForm> {
  late final name = TextEditingController(text: widget.pet?.name);
  late final breed = TextEditingController(text: widget.pet?.breed);
  late final weight = TextEditingController(
    text: widget.pet?.weight?.toString(),
  );
  late String species = widget.pet?.species ?? 'Perro';
  late String sex = widget.pet?.sex ?? 'Sin especificar';
  late DateTime? born = widget.pet?.born;
  late String? photo = widget.pet?.photo;
  late final id = widget.pet?.id ?? widget.agenda.newId();
  bool picking = false;

  @override
  void dispose() {
    name.dispose();
    breed.dispose();
    weight.dispose();
    super.dispose();
  }

  Future<void> pickPhoto() async {
    setState(() => picking = true);
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 640,
        maxHeight: 640,
        imageQuality: 75,
      );
      if (picked == null) return;
      if (await picked.length() > 300000) {
        if (mounted) message(context, 'Elige una foto de menos de 300 KB.');
        return;
      }
      final value = base64Encode(await picked.readAsBytes());
      if (mounted) setState(() => photo = value);
    } catch (_) {
      if (mounted) message(context, 'No se pudo abrir la foto.');
    } finally {
      if (mounted) setState(() => picking = false);
    }
  }

  double? get kilos => double.tryParse(weight.text.trim().replaceAll(',', '.'));

  @override
  Widget build(BuildContext context) => RecordDialog(
    title: widget.pet == null ? 'Nueva mascota' : 'Editar mascota',
    fields: [
      if (photo case final data?)
        Center(
          child: CircleAvatar(
            radius: 32,
            backgroundImage: MemoryImage(base64Decode(data)),
          ),
        ),
      OutlinedButton.icon(
        onPressed: picking ? null : pickPhoto,
        icon: const Icon(Icons.photo_library_outlined),
        label: Text(photo == null ? 'Elegir foto' : 'Cambiar foto'),
      ),
      if (photo != null)
        TextButton(
          onPressed: () => setState(() => photo = null),
          child: const Text('Quitar foto'),
        ),
      TextFormField(
        controller: name,
        maxLength: 60,
        decoration: const InputDecoration(labelText: 'Nombre'),
        validator: requiredText,
      ),
      SelectField(
        label: 'Especie',
        icon: Icons.pets,
        value: species,
        options: const ['Perro', 'Gato'],
        onChanged: (value) => setState(() => species = value),
      ),
      TextFormField(
        controller: breed,
        maxLength: 60,
        decoration: const InputDecoration(labelText: 'Raza (opcional)'),
      ),
      SelectField(
        label: 'Sexo',
        icon: Icons.badge_outlined,
        value: sex,
        options: const ['Sin especificar', 'Hembra', 'Macho'],
        onChanged: (value) => setState(() => sex = value),
      ),
      TextFormField(
        controller: weight,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: const InputDecoration(labelText: 'Peso en kg (opcional)'),
        validator: (value) =>
            (value ?? '').trim().isEmpty ||
                (kilos != null && kilos!.isFinite && kilos! > 0)
            ? null
            : 'Introduce un peso válido',
      ),
      DateFieldButton(
        label: 'Fecha de nacimiento (opcional)',
        value: born,
        onPressed: () async {
          final value = await chooseDate(
            context,
            born,
            first: DateTime(1980),
            last: DateTime.now(),
          );
          if (mounted && value != null) setState(() => born = value);
        },
      ),
    ],
    save: () async {
      if (picking) return false;
      await widget.agenda
          .savePet(
            Pet(
              id: id,
              name: name.text.trim(),
              species: species,
              breed: breed.text.trim(),
              sex: sex,
              born: born,
              weight: kilos,
              photo: photo,
            ),
          )
          .timeout(const Duration(seconds: 6));
      return true;
    },
  );
}

class EntryForm extends StatefulWidget {
  const EntryForm(this.agenda, this.petId, {super.key, this.item});
  final Agenda agenda;
  final String petId;
  final MapEntry<String, HealthEntry>? item;

  @override
  State<EntryForm> createState() => _EntryFormState();
}

class _EntryFormState extends State<EntryForm> {
  late final name = TextEditingController(text: widget.item?.value.name);
  late final professional = TextEditingController(
    text: widget.item?.value.professional,
  );
  late String kind = widget.item?.value.kind ?? 'Vacuna';
  late DateTime applied =
      widget.item?.value.date ?? DateUtils.dateOnly(DateTime.now());
  late DateTime? due = widget.item?.value.due;
  late final id = widget.item?.key ?? widget.agenda.newId();

  @override
  void dispose() {
    name.dispose();
    professional.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RecordDialog(
    title: widget.item == null ? 'Registrar cuidado' : 'Editar cuidado',
    fields: [
      SelectField(
        label: 'Tipo',
        icon: Icons.medical_services_outlined,
        value: kind,
        options: const [
          'Vacuna',
          'Desparasitación interna',
          'Desparasitación externa',
        ],
        onChanged: (value) => setState(() => kind = value),
      ),
      TextFormField(
        controller: name,
        maxLength: 80,
        decoration: const InputDecoration(labelText: 'Vacuna o producto'),
        validator: requiredText,
      ),
      TextFormField(
        controller: professional,
        maxLength: 80,
        decoration: const InputDecoration(labelText: 'Veterinario (opcional)'),
      ),
      DateFieldButton(
        label: 'Aplicación',
        value: applied,
        onPressed: () async {
          final value = await chooseDate(
            context,
            applied,
            first: DateTime(1980),
            last: DateTime.now(),
          );
          if (mounted && value != null) {
            setState(() {
              applied = value;
              if (due?.isBefore(applied) ?? false) due = null;
            });
          }
        },
      ),
      FormField<DateTime>(
        key: ValueKey(due),
        initialValue: due,
        validator: (value) =>
            value == null ? 'Elige una fecha para la próxima dosis' : null,
        builder: (field) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DateFieldButton(
              label: 'Elegir próxima dosis',
              value: due,
              onPressed: () async {
                final value = await chooseDate(
                  context,
                  due,
                  first: applied,
                  last: DateTime(DateTime.now().year + 20),
                );
                if (mounted && value != null) setState(() => due = value);
              },
            ),
            if (field.errorText case final detail?)
              Text(
                detail,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      ),
    ],
    save: () async {
      await widget.agenda
          .saveEntry(
            widget.petId,
            id,
            HealthEntry(
              kind,
              name.text.trim(),
              professional.text.trim(),
              applied,
              due!,
            ),
          )
          .timeout(const Duration(seconds: 6));
      return true;
    },
  );
}

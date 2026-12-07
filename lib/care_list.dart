import 'package:material_ui/material_ui.dart';

import 'design.dart';
import 'models.dart';

bool dueThisWeek(DateTime date, DateTime today) {
  final from = DateTime(today.year, today.month, today.day);
  final until = DateTime(today.year, today.month, today.day + 7);
  return !date.isBefore(from) && date.isBefore(until);
}

class CareList extends StatefulWidget {
  const CareList({
    super.key,
    required this.events,
    required this.today,
    required this.hasPets,
    required this.openPet,
    required this.addCare,
  });
  final List<(Pet, HealthEntry)> events;
  final DateTime today;
  final bool hasPets;
  final ValueChanged<String> openPet;
  final VoidCallback addCare;
  @override
  State<CareList> createState() => _CareListState();
}

class _CareListState extends State<CareList> {
  bool week = false;
  @override
  Widget build(BuildContext context) {
    final strings = MaterialLocalizations.of(context);
    final events = widget.events.where(
      (event) => !week || dueThisWeek(event.$2.due, widget.today),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.hasPets) ...[
          FilledButton.icon(
            onPressed: widget.addCare,
            icon: const Icon(Icons.add),
            label: const Text('Registrar cuidado'),
          ),
          const SizedBox(height: 16),
        ],
        if (widget.events.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Todos'),
                  selected: !week,
                  onSelected: (_) => setState(() => week = false),
                ),
                ChoiceChip(
                  label: const Text('Próximos 7 días'),
                  selected: week,
                  onSelected: (_) => setState(() => week = true),
                ),
              ],
            ),
          ),
        if (events.isEmpty)
          AgendaEmpty(
            icon: Icons.calendar_today_outlined,
            title: week && widget.events.isNotEmpty
                ? 'Semana sin dosis previstas'
                : 'Agenda sin próximas dosis',
            detail: !widget.hasPets
                ? 'Agrega tu primera mascota para abrir su carnet.'
                : week && widget.events.isNotEmpty
                ? 'Selecciona Todos para ver las fechas posteriores.'
                : 'Registra un cuidado con su próxima fecha para verlo aquí.',
          ),
        for (final (pet, entry) in events)
          Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => widget.openPet(pet.id),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        color: DateUtils.isSameDay(entry.due, widget.today)
                            ? lime
                            : const Color(0xffedf2e8),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: ExcludeSemantics(
                        child: Column(
                          children: [
                            Text(
                              '${entry.due.day}',
                              style: const TextStyle(
                                color: pine,
                                fontWeight: FontWeight.w800,
                                fontSize: 23,
                              ),
                            ),
                            Text(
                              const [
                                'ENE',
                                'FEB',
                                'MAR',
                                'ABR',
                                'MAY',
                                'JUN',
                                'JUL',
                                'AGO',
                                'SEP',
                                'OCT',
                                'NOV',
                                'DIC',
                              ][entry.due.month - 1],
                              style: const TextStyle(
                                color: pine,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.name,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          Text('${pet.name} · ${entry.kind}'),
                          Text(
                            DateUtils.isSameDay(entry.due, widget.today)
                                ? 'Hoy · ${strings.formatCompactDate(entry.due)}'
                                : strings.formatCompactDate(entry.due),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: pine),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class AgendaEmpty extends StatelessWidget {
  const AgendaEmpty({
    super.key,
    required this.icon,
    required this.title,
    required this.detail,
  });
  final IconData icon;
  final String title, detail;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xffe9f1da),
            child: Icon(icon, color: pine),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(detail),
        ],
      ),
    ),
  );
}

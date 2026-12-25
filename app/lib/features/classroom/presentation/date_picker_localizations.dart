import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'class_dates.dart';

/// The date picker's words and date formats in Portuguese. The app has no
/// `flutter_localizations` yet, and the default picker would read what is
/// typed as month/day/year.
const datePickerPtBrDelegate = _Delegate();

final class _Delegate extends LocalizationsDelegate<MaterialLocalizations> {
  const _Delegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      SynchronousFuture(const _PtBr());

  @override
  bool shouldReload(_Delegate old) => false;
}

const _months = [
  'janeiro',
  'fevereiro',
  'março',
  'abril',
  'maio',
  'junho',
  'julho',
  'agosto',
  'setembro',
  'outubro',
  'novembro',
  'dezembro',
];

/// Monday first, as [DateTime.weekday] counts.
const _weekdays = [
  'segunda-feira',
  'terça-feira',
  'quarta-feira',
  'quinta-feira',
  'sexta-feira',
  'sábado',
  'domingo',
];

/// Only what the date picker shows or reads out.
final class _PtBr extends DefaultMaterialLocalizations {
  const _PtBr();

  static String _month(DateTime date) => _months[date.month - 1];

  static String _weekday(DateTime date) => _weekdays[date.weekday - 1];

  @override
  String formatCompactDate(DateTime date) => formatDay(date);

  @override
  DateTime? parseCompactDate(String? inputString) {
    final match = RegExp(r'^(\d{1,2})/(\d{1,2})/(\d{4})$')
        .firstMatch(inputString?.trim() ?? '');
    if (match == null) return null;
    final [day, month, year] = [
      for (var group = 1; group <= 3; group++) int.parse(match.group(group)!),
    ];
    final date = DateTime(year, month, day);
    // DateTime rolls 31/02 over to March.
    return date.day == day && date.month == month ? date : null;
  }

  @override
  String formatShortDate(DateTime date) => formatDay(date);

  @override
  String formatMediumDate(DateTime date) =>
      '${_weekday(date).substring(0, 3)}, ${date.day} de '
      '${_month(date).substring(0, 3)}';

  @override
  String formatFullDate(DateTime date) =>
      '${_weekday(date)}, ${date.day} de ${_month(date)} de ${date.year}';

  @override
  String formatMonthYear(DateTime date) => '${_month(date)} de ${date.year}';

  /// Sunday first.
  @override
  List<String> get narrowWeekdays => const ['D', 'S', 'T', 'Q', 'Q', 'S', 'S'];

  @override
  String get dateHelpText => 'dd/mm/aaaa';

  @override
  String get datePickerHelpText => 'Data de término';

  @override
  String get dateInputLabel => 'Data de término';

  // The picker's field has a fixed height, so its errors are short.
  @override
  String get invalidDateFormatLabel => 'Use dd/mm/aaaa.';

  @override
  String get dateOutOfRangeLabel => 'Data fora do período.';

  @override
  String get cancelButtonLabel => 'Cancelar';

  @override
  String get okButtonLabel => 'OK';

  @override
  String get inputDateModeButtonLabel => 'Digitar a data';

  @override
  String get calendarModeButtonLabel => 'Ver o calendário';

  @override
  String get previousMonthTooltip => 'Mês anterior';

  @override
  String get nextMonthTooltip => 'Próximo mês';

  @override
  String get selectYearSemanticsLabel => 'Escolher o ano';

  @override
  String get currentDateLabel => 'Hoje';

  @override
  String get selectedDateLabel => 'Selecionada';

  @override
  String get dialogLabel => 'Caixa de diálogo';

  @override
  String get modalBarrierDismissLabel => 'Fechar';
}

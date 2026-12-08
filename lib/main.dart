import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(
    AppScope(
      state: AppState(MockRepository()),
      child: const DarkhanHospitalApp(),
    ),
  );
}

// =============================================================================
// Тохиргоо, өнгө
// =============================================================================

class HospitalConfig {
  HospitalConfig._();

  static const name = 'Дархан-Уул аймгийн Нэгдсэн эмнэлэг';
  static const address = 'Дархан-Уул аймаг, Дархан сум';
  static const workingHours = 'Даваа–Баасан, 08:30–17:00';
  static const emergencyPhone = '103';
  static const foundedYear = 1972;
}

class AppColors {
  AppColors._();

  static const primary = Color(0xFF0B6E99);
  static const background = Color(0xFFF4F7FA);
  static const muted = Color(0xFFF0F4F7);
  static const success = Color(0xFF2E7D32);
  static const warning = Color(0xFFB45309);
  static const danger = Color(0xFFC62828);
  static const textMuted = Color(0xFF5F6B76);
}

InputDecoration inputDecoration(String label, {String? hint, IconData? icon}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    prefixIcon: icon == null ? null : Icon(icon),
    filled: true,
    fillColor: Colors.white,
    border: const OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
    ),
  );
}

/// DartPad дээр утсаар залгах боломжгүй тул мэдэгдэл харуулна.
void demoAction(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}

// =============================================================================
// Монгол огноо, шалгалтууд
// =============================================================================

class MnDate {
  MnDate._();

  static const weekdays = [
    'Даваа',
    'Мягмар',
    'Лхагва',
    'Пүрэв',
    'Баасан',
    'Бямба',
    'Ням',
  ];
  static const weekdaysShort = ['Да', 'Мя', 'Лх', 'Пү', 'Ба', 'Бя', 'Ня'];

  static String weekday(DateTime d) => weekdays[d.weekday - 1];
  static String weekdayShort(DateTime d) => weekdaysShort[d.weekday - 1];
  static String month(DateTime d) => '${d.month}-р сар';
  static String monthDay(DateTime d) => '${d.month}-р сарын ${d.day}';
  static String full(DateTime d) =>
      '${d.year} оны ${monthDay(d)}, ${weekday(d)}';
  static String numeric(DateTime d) =>
      '${d.year}.${_two(d.month)}.${_two(d.day)}';
  static String time(DateTime d) => '${_two(d.hour)}:${_two(d.minute)}';
  static String timeRange(DateTime a, DateTime b) => '${time(a)}–${time(b)}';
  static String hm(int minutes) =>
      '${_two(minutes ~/ 60)}:${_two(minutes % 60)}';
  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static String relativeDay(DateTime d) {
    final diff = dateOnly(d).difference(dateOnly(DateTime.now())).inDays;
    if (diff == 0) return 'Өнөөдөр';
    if (diff == 1) return 'Маргааш';
    if (diff == 2) return 'Нөгөөдөр';
    return weekday(d);
  }

  static String _two(int n) => n.toString().padLeft(2, '0');
}

class Validators {
  Validators._();

  static final _phone = RegExp(r'^[6-9]\d{7}$');
  static final _register = RegExp(r'^[А-ЯЁӨҮ]{2}\d{8}$');
  static final _name = RegExp(r'^[А-Яа-яЁёӨөҮүA-Za-z -]{2,40}$');

  static String normalizePhone(String input) {
    var v = input.replaceAll(RegExp(r'[\s\-()]'), '');
    if (v.startsWith('+')) v = v.substring(1);
    if (v.length == 11 && v.startsWith('976')) v = v.substring(3);
    return v;
  }

  static String? phone(String? value) {
    final v = normalizePhone(value ?? '');
    if (v.isEmpty) return 'Утасны дугаараа оруулна уу';
    if (!_phone.hasMatch(v)) return '8 оронтой зөв дугаар оруулна уу';
    return null;
  }

  static String normalizeRegister(String input) =>
      input.replaceAll(RegExp(r'\s'), '').toUpperCase();

  static String? register(String? value) {
    final v = normalizeRegister(value ?? '');
    if (v.isEmpty) return 'Регистрийн дугаараа оруулна уу';
    if (!_register.hasMatch(v)) return 'Жишээ нь: "**12345678" (2 үсэг, 8 тоо)';
    if (birthDate(v) == null) return 'Регистрийн дугаар буруу байна';
    return null;
  }

  static DateTime? birthDate(String register) {
    final v = normalizeRegister(register);
    if (!_register.hasMatch(v)) return null;
    final yy = int.parse(v.substring(2, 4));
    var mm = int.parse(v.substring(4, 6));
    final dd = int.parse(v.substring(6, 8));
    var year = 1900 + yy;
    if (mm > 20) {
      mm -= 20;
      year = 2000 + yy;
    }
    if (mm < 1 || mm > 12 || dd < 1 || dd > 31) return null;
    final date = DateTime(year, mm, dd);
    if (date.month != mm || date.day != dd || date.isAfter(DateTime.now()))
      return null;
    return date;
  }

  static String? name(String? value, String label) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return '$label хоосон байна';
    if (!_name.hasMatch(v)) return '$label зөвхөн үсгээс бүрдэнэ';
    return null;
  }
}

class Department {
  const Department(
    this.id,
    this.name,
    this.shortName,
    this.description,
    this.iconKey,
    this.location,
  );

  final String id, name, shortName, description, iconKey, location;
}

class Doctor {
  const Doctor({
    required this.id,
    required this.department,
    required this.name,
    required this.specialty,
    required this.rank,
    required this.experienceYears,
    required this.room,
    required this.workingWeekdays,
    this.dayStart = 8 * 60 + 30,
    this.dayEnd = 16 * 60 + 30,
    this.slotMinutes = 20,
    this.bio = '',
  });

  final String id;
  final Department department;
  final String name, specialty, rank, room, bio;
  final int experienceYears;

  final List<int> workingWeekdays;

  final int dayStart, dayEnd, slotMinutes;

  bool worksOn(DateTime day) => workingWeekdays.contains(day.weekday);

  String get initials {
    final parts = name
        .split(RegExp(r'[.\s]+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1);
    return parts[0].substring(0, 1) + parts[1].substring(0, 1);
  }

  String get daysLabel =>
      workingWeekdays.map((d) => MnDate.weekdaysShort[d - 1]).join(', ');
  String get hoursLabel => '${MnDate.hm(dayStart)}–${MnDate.hm(dayEnd)}';
}

class TimeSlot {
  const TimeSlot({
    required this.start,
    required this.end,
    required this.available,
    required this.queueNumber,
  });

  final DateTime start, end;
  final bool available;
  final int queueNumber;
}

class Patient {
  const Patient({
    required this.id,
    required this.phone,
    required this.lastName,
    required this.firstName,
    required this.register,
  });

  final String id, phone, lastName, firstName, register;

  String get fullName => '$lastName $firstName'.trim();

  String get initials {
    final s =
        (lastName.isEmpty ? '' : lastName.substring(0, 1)) +
        (firstName.isEmpty ? '' : firstName.substring(0, 1));
    return s.isEmpty ? '?' : s.toUpperCase();
  }
}

enum PaymentType { insurance, paid }

extension PaymentTypeLabel on PaymentType {
  String get label => switch (this) {
    PaymentType.insurance => 'Эрүүл мэндийн даатгалаар',
    PaymentType.paid => 'Төлбөртэй',
  };
}

enum AppointmentStatus { booked, cancelled }

class Appointment {
  const Appointment({
    required this.id,
    required this.patientId,
    required this.doctor,
    required this.start,
    required this.end,
    required this.queueNumber,
    required this.reason,
    required this.paymentType,
    required this.hasReferral,
    required this.status,
  });

  static const minCancelNotice = Duration(hours: 2);

  final String id, patientId, reason;
  final Doctor doctor;
  final DateTime start, end;
  final int queueNumber;
  final PaymentType paymentType;
  final bool hasReferral;
  final AppointmentStatus status;

  bool isUpcomingAt(DateTime now) =>
      status == AppointmentStatus.booked && end.isAfter(now);

  bool canCancelAt(DateTime now) =>
      status == AppointmentStatus.booked &&
      start.difference(now) >= minCancelNotice;

  String statusLabelAt(DateTime now) {
    if (status == AppointmentStatus.cancelled) return 'Цуцлагдсан';
    return end.isAfter(now) ? 'Баталгаажсан' : 'Дууссан';
  }

  Appointment cancelled() => Appointment(
    id: id,
    patientId: patientId,
    doctor: doctor,
    start: start,
    end: end,
    queueNumber: queueNumber,
    reason: reason,
    paymentType: paymentType,
    hasReferral: hasReferral,
    status: AppointmentStatus.cancelled,
  );
}

class BookingRequest {
  const BookingRequest({
    required this.patient,
    required this.doctor,
    required this.slot,
    required this.reason,
    required this.paymentType,
    required this.hasReferral,
  });

  final Patient patient;
  final Doctor doctor;
  final TimeSlot slot;
  final String reason;
  final PaymentType paymentType;
  final bool hasReferral;
}

class BookingException implements Exception {
  const BookingException(this.message);

  final String message;

  @override
  String toString() => message;
}

// =============================================================================
// Жишээ өгөгдөл (ЗОХИОМОЛ)
// =============================================================================

const departments = <Department>[
  Department(
    'dotor',
    'Дотрын тасаг',
    'Дотор',
    'Ходоод гэдэс, элэг, бөөр, амьсгалын замын өвчин',
    'internal',
    'Амбулатори, 1 давхар',
  ),
  Department(
    'zurh',
    'Зүрх судасны кабинет',
    'Зүрх судас',
    'Даралт ихсэх, зүрхний хэм алдагдал, зүрхний дутагдал',
    'heart',
    'Амбулатори, 2 давхар',
  ),
  Department(
    'dotood',
    'Дотоод шүүрлийн кабинет',
    'Дотоод шүүрэл',
    'Чихрийн шижин, бамбай булчирхайн өвчин',
    'endocrine',
    'Амбулатори, 2 давхар',
  ),
  Department(
    'medrel',
    'Мэдрэлийн тасаг',
    'Мэдрэл',
    'Толгой өвдөх, нуруу, тархины цусан хангамжийн өвчин',
    'neuro',
    'Амбулатори, 2 давхар',
  ),
  Department(
    'khuukhed',
    'Хүүхдийн тасаг',
    'Хүүхэд',
    '0–18 насны хүүхдийн үзлэг, зөвлөгөө',
    'child',
    'Амбулатори, 1 давхар',
  ),
  Department(
    'emegtei',
    'Эх барих, эмэгтэйчүүдийн тасаг',
    'Эмэгтэйчүүд',
    'Жирэмсний хяналт, эмэгтэйчүүдийн үзлэг',
    'women',
    'Амбулатори, 1 давхар',
  ),
  Department(
    'mes',
    'Мэс заслын тасаг',
    'Мэс засал',
    'Ерөнхий мэс засал, мэс заслын дараах хяналт',
    'surgery',
    'Амбулатори, 3 давхар',
  ),
  Department(
    'gemtel',
    'Гэмтэл согогийн тасаг',
    'Гэмтэл',
    'Яс, үе мөч, шөрмөсний гэмтэл, өвчин',
    'trauma',
    'Амбулатори, 1 давхар',
  ),
  Department(
    'nud',
    'Нүдний кабинет',
    'Нүд',
    'Хараа шалгах, нүдний даралт, болор цайх',
    'eye',
    'Амбулатори, 3 давхар',
  ),
  Department(
    'chkh',
    'Чих хамар хоолойн кабинет',
    'Чих хамар хоолой',
    'Чих, хамар, хоолой, синусын өвчин',
    'ent',
    'Амбулатори, 3 давхар',
  ),
  Department(
    'arts',
    'Арьс харшлын кабинет',
    'Арьс харшил',
    'Арьсны өвчин, харшил',
    'skin',
    'Амбулатори, 2 давхар',
  ),
  Department(
    'shud',
    'Шүдний кабинет',
    'Шүд',
    'Шүдний үзлэг, эмчилгээ',
    'dental',
    'Амбулатори, 1 давхар',
  ),
  Department(
    'ulamjlalt',
    'Уламжлалт анагаахын тасаг',
    'Уламжлалт',
    'Зүү, төөнүүр, бариа засал',
    'traditional',
    'Амбулатори, 1 давхар',
  ),
];

const _morningEnd = 12 * 60 + 30;
const _pmStart = 13 * 60 + 30;
const _pmEnd = 17 * 60;

final doctors = <Doctor>[
  _doc(
    'd1',
    'dotor',
    'Б.Болормаа',
    'Дотрын эмч',
    'Тэргүүлэх зэргийн эмч',
    18,
    '104 тоот',
    [1, 2, 3, 4, 5],
    bio: 'Ходоод гэдэс, элэгний өвчний чиглэлээр мэргэшсэн.',
  ),
  _doc(
    'd2',
    'dotor',
    'Д.Ганбаатар',
    'Дотрын эмч',
    'Ахлах зэргийн эмч',
    9,
    '105 тоот',
    [1, 2, 3, 4, 5],
    start: _pmStart,
    end: _pmEnd,
    bio: 'Бөөр, шээсний замын өвчин.',
  ),
  _doc(
    'd3',
    'zurh',
    'Ц.Энхтуяа',
    'Зүрх судасны эмч',
    'Зөвлөх зэргийн эмч',
    25,
    '210 тоот',
    [1, 3, 5],
    bio: 'Артерийн даралт ихсэх, зүрхний дутагдлын хяналт.',
  ),
  _doc(
    'd4',
    'dotood',
    'Я.Хулан',
    'Дотоод шүүрлийн эмч',
    'Ахлах зэргийн эмч',
    11,
    '214 тоот',
    [2, 4],
  ),
  _doc(
    'd5',
    'medrel',
    'Г.Мөнхбаяр',
    'Мэдрэлийн эмч',
    'Тэргүүлэх зэргийн эмч',
    15,
    '220 тоот',
    [1, 2, 3, 4, 5],
  ),
  _doc(
    'd6',
    'medrel',
    'О.Сарантуяа',
    'Мэдрэлийн эмч',
    'Ахлах зэргийн эмч',
    7,
    '221 тоот',
    [1, 2, 4],
    end: _morningEnd,
  ),
  _doc(
    'd7',
    'khuukhed',
    'Н.Оюунчимэг',
    'Хүүхдийн эмч',
    'Тэргүүлэх зэргийн эмч',
    20,
    '110 тоот',
    [1, 2, 3, 4, 5],
  ),
  _doc(
    'd8',
    'khuukhed',
    'Э.Тэмүүлэн',
    'Хүүхдийн эмч',
    'Ахлах зэргийн эмч',
    6,
    '111 тоот',
    [1, 3, 5],
  ),
  _doc(
    'd9',
    'emegtei',
    'С.Нармандах',
    'Эх барих, эмэгтэйчүүдийн эмч',
    'Зөвлөх зэргийн эмч',
    22,
    '120 тоот',
    [1, 2, 3, 4, 5],
  ),
  _doc(
    'd10',
    'emegtei',
    'Ж.Алтанцэцэг',
    'Эх барих, эмэгтэйчүүдийн эмч',
    'Ахлах зэргийн эмч',
    10,
    '121 тоот',
    [2, 4],
    start: _pmStart,
    end: _pmEnd,
  ),
  _doc(
    'd11',
    'mes',
    'Т.Батбаяр',
    'Мэс засалч эмч',
    'Тэргүүлэх зэргийн эмч',
    16,
    '305 тоот',
    [1, 3, 5],
    end: _morningEnd,
  ),
  _doc(
    'd12',
    'gemtel',
    'Л.Эрдэнэбат',
    'Гэмтэл согогийн эмч',
    'Ахлах зэргийн эмч',
    12,
    '130 тоот',
    [1, 2, 3, 4, 5],
  ),
  _doc(
    'd13',
    'nud',
    'Х.Должинсүрэн',
    'Нүдний эмч',
    'Тэргүүлэх зэргийн эмч',
    19,
    '310 тоот',
    [1, 2, 3, 4],
  ),
  _doc(
    'd14',
    'chkh',
    'М.Цэцэгмаа',
    'Чих хамар хоолойн эмч',
    'Ахлах зэргийн эмч',
    13,
    '312 тоот',
    [1, 2, 3, 4, 5],
  ),
  _doc(
    'd15',
    'arts',
    'П.Уянга',
    'Арьс харшлын эмч',
    'Ахлах зэргийн эмч',
    8,
    '230 тоот',
    [2, 3, 5],
  ),
  _doc(
    'd16',
    'shud',
    'Ч.Бат-Эрдэнэ',
    'Шүдний эмч',
    'Тэргүүлэх зэргийн эмч',
    14,
    '140 тоот',
    [1, 2, 3, 4, 5],
    slot: 30,
  ),
  _doc(
    'd17',
    'shud',
    'А.Номин',
    'Шүдний эмч',
    'Ахлах зэргийн эмч',
    5,
    '141 тоот',
    [1, 2, 3, 4, 5, 6],
    slot: 30,
    end: _morningEnd,
  ),
  _doc(
    'd18',
    'ulamjlalt',
    'Р.Лхагвасүрэн',
    'Уламжлалт анагаахын эмч',
    'Тэргүүлэх зэргийн эмч',
    21,
    '150 тоот',
    [1, 2, 3, 4, 5],
    slot: 30,
    bio: 'Зүү эмчилгээ, төөнүүр, бариа засал.',
  ),
];

Doctor _doc(
  String id,
  String departmentId,
  String name,
  String specialty,
  String rank,
  int years,
  String room,
  List<int> days, {
  int start = 8 * 60 + 30,
  int end = 16 * 60 + 30,
  int slot = 20,
  String bio = '',
}) {
  return Doctor(
    id: id,
    department: departments.firstWhere((d) => d.id == departmentId),
    name: name,
    specialty: specialty,
    rank: rank,
    experienceYears: years,
    room: room,
    workingWeekdays: days,
    dayStart: start,
    dayEnd: end,
    slotMinutes: slot,
    bio: bio,
  );
}

// =============================================================================
// Туршилтын "сервер" (санах ойд)
// =============================================================================

class MockRepository {
  MockRepository({this.latency = const Duration(milliseconds: 350)});

  static const demoOtp = '1234';
  static const lunchStart = 12 * 60 + 30;
  static const lunchEnd = 13 * 60 + 30;

  final Duration latency;
  final _patients = <String, Patient>{};
  final _appointments = <Appointment>[];

  Future<void> _delay() => Future<void>.delayed(latency);

  Future<void> requestOtp(String phone) => _delay();

  Future<bool> verifyOtp(String phone, String code) async {
    await _delay();
    return code == demoOtp;
  }

  Patient? findPatient(String phone) => _patients[phone];

  Future<Patient> savePatient(Patient p) async {
    await _delay();
    final saved = Patient(
      id: p.id.isEmpty ? 'P${p.phone}' : p.id,
      phone: p.phone,
      lastName: p.lastName,
      firstName: p.firstName,
      register: p.register,
    );
    _patients[saved.phone] = saved;
    return saved;
  }

  Future<List<Department>> getDepartments() async {
    await _delay();
    return departments;
  }

  Future<List<Doctor>> getDoctors({String? departmentId}) async {
    await _delay();
    return doctors
        .where((d) => departmentId == null || d.department.id == departmentId)
        .toList();
  }

  Future<List<TimeSlot>> getSlots(Doctor doctor, DateTime date) async {
    await _delay();
    return _buildSlots(doctor, date);
  }

  List<Appointment> appointmentsOf(String patientId) =>
      _appointments.where((a) => a.patientId == patientId).toList();

  List<TimeSlot> _buildSlots(Doctor doctor, DateTime date) {
    final day = MnDate.dateOnly(date);
    if (!doctor.worksOn(day)) return const [];
    final now = DateTime.now();
    final booked = <DateTime>{
      for (final a in _appointments)
        if (a.doctor.id == doctor.id && a.status == AppointmentStatus.booked)
          a.start,
    };
    final slots = <TimeSlot>[];
    var queue = 0;
    for (
      var m = doctor.dayStart;
      m + doctor.slotMinutes <= doctor.dayEnd;
      m += doctor.slotMinutes
    ) {
      if (m < lunchEnd && m + doctor.slotMinutes > lunchStart)
        continue; // цайны цаг
      queue++;
      final start = DateTime(day.year, day.month, day.day, m ~/ 60, m % 60);
      final available =
          start.isAfter(now) &&
          !booked.contains(start) &&
          !_takenByOthers(doctor.id, start);
      slots.add(
        TimeSlot(
          start: start,
          end: start.add(Duration(minutes: doctor.slotMinutes)),
          available: available,
          queueNumber: queue,
        ),
      );
    }
    return slots;
  }

  /// Бусад хүн захиалсан мэт харагдуулахын тулд ~35% цагийг тогтмол хаана.
  bool _takenByOthers(String doctorId, DateTime start) {
    var h = 0x811c9dc5;
    for (final c in '$doctorId|${start.toIso8601String()}'.codeUnits) {
      h ^= c;
      h = (h * 0x01000193) & 0xffffffff;
    }
    return h % 100 < 35;
  }

  Future<Appointment> book(BookingRequest r) async {
    await _delay();
    final matches = _buildSlots(
      r.doctor,
      r.slot.start,
    ).where((s) => s.start == r.slot.start);
    if (matches.isEmpty || !matches.first.available) {
      throw const BookingException(
        'Уучлаарай, энэ цагийг өөр хүн захиалчихлаа. Өөр цаг сонгоно уу.',
      );
    }
    final slot = matches.first;
    final mine = _appointments.where(
      (a) =>
          a.patientId == r.patient.id && a.status == AppointmentStatus.booked,
    );
    if (mine.any(
      (a) =>
          a.doctor.id == r.doctor.id && MnDate.isSameDay(a.start, slot.start),
    )) {
      throw const BookingException(
        'Та энэ эмчид энэ өдөр аль хэдийн цаг захиалсан байна.',
      );
    }
    if (mine.any(
      (a) => a.start.isBefore(slot.end) && a.end.isAfter(slot.start),
    )) {
      throw const BookingException('Танд энэ цагт өөр эмчийн захиалга байна.');
    }
    final appointment = Appointment(
      id: 'A${DateTime.now().microsecondsSinceEpoch}',
      patientId: r.patient.id,
      doctor: r.doctor,
      start: slot.start,
      end: slot.end,
      queueNumber: slot.queueNumber,
      reason: r.reason.trim(),
      paymentType: r.paymentType,
      hasReferral: r.hasReferral,
      status: AppointmentStatus.booked,
    );
    _appointments.add(appointment);
    return appointment;
  }

  Future<void> cancel(String appointmentId) async {
    await _delay();
    final i = _appointments.indexWhere((a) => a.id == appointmentId);
    if (i < 0) throw const BookingException('Захиалга олдсонгүй.');
    if (!_appointments[i].canCancelAt(DateTime.now())) {
      throw const BookingException(
        'Үзлэгт 2 цагаас бага хугацаа үлдсэн тул цуцлах боломжгүй. Эмнэлгийн бүртгэлд хандана уу.',
      );
    }
    _appointments[i] = _appointments[i].cancelled();
  }
}

// =============================================================================
// Аппын төлөв
// =============================================================================

class AppState extends ChangeNotifier {
  AppState(this.repo);

  final MockRepository repo;

  String? phone;
  Patient? patient;
  int tab = 0;

  bool get isLoggedIn => phone != null;

  void setTab(int value) {
    tab = value;
    notifyListeners();
  }

  Future<void> requestOtp(String value) => repo.requestOtp(value);

  Future<bool> verifyOtp(String value, String code) async {
    if (!await repo.verifyOtp(value, code)) return false;
    phone = value;
    patient = repo.findPatient(value);
    tab = 0;
    notifyListeners();
    return true;
  }

  Future<void> saveProfile({
    required String lastName,
    required String firstName,
    required String register,
  }) async {
    final p = phone;
    if (p == null) return;
    patient = await repo.savePatient(
      Patient(
        id: patient?.id ?? '',
        phone: p,
        lastName: lastName,
        firstName: firstName,
        register: register,
      ),
    );
    notifyListeners();
  }

  void logout() {
    phone = null;
    patient = null;
    tab = 0;
    notifyListeners();
  }

  List<Appointment> get _mine {
    final p = patient;
    return p == null ? const <Appointment>[] : repo.appointmentsOf(p.id);
  }

  List<Appointment> get upcoming {
    final now = DateTime.now();
    return _mine.where((a) => a.isUpcomingAt(now)).toList()
      ..sort((a, b) => a.start.compareTo(b.start));
  }

  List<Appointment> get history {
    final now = DateTime.now();
    return _mine.where((a) => !a.isUpcomingAt(now)).toList()
      ..sort((a, b) => b.start.compareTo(a.start));
  }

  Appointment? get next {
    final list = upcoming;
    return list.isEmpty ? null : list.first;
  }

  Future<Appointment> book(BookingRequest request) async {
    final appointment = await repo.book(request);
    notifyListeners();
    return appointment;
  }

  Future<void> cancel(Appointment appointment) async {
    await repo.cancel(appointment.id);
    notifyListeners();
  }
}

/// Төлөвийг виджетийн модонд дамжуулна (provider package-гүйгээр).
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  /// build дотор: төлөв өөрчлөгдөхөд дахин зурна.
  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// initState болон товчны үйлдэл дотор.
  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

// =============================================================================
// Апп
// =============================================================================

class DarkhanHospitalApp extends StatelessWidget {
  const DarkhanHospitalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Дархан Эмнэлэг — Цаг захиалга',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        scaffoldBackgroundColor: AppColors.background,
      ),
      // Том дэлгэц дээр утасны өргөнтэй харагдуулна.
      builder: (context, child) => ColoredBox(
        color: const Color(0xFFDDE3E8),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: child,
          ),
        ),
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    if (!state.isLoggedIn) return const LoginScreen();
    if (state.patient == null) return const ProfileSetupScreen();
    return const HomeShell();
  }
}

// =============================================================================
// Нийтлэг виджетүүд
// =============================================================================

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.actionLabel, this.onAction});

  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final label = actionLabel;
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          if (label != null && onAction != null)
            TextButton(onPressed: onAction, child: Text(label)),
        ],
      ),
    );
  }
}

enum BannerTone { info, warning, danger }

class InfoBanner extends StatelessWidget {
  const InfoBanner({
    super.key,
    required this.text,
    this.icon,
    this.tone = BannerTone.info,
  });

  final String text;
  final IconData? icon;
  final BannerTone tone;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (Color bg, Color fg, IconData defaultIcon) = switch (tone) {
      BannerTone.info => (
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
        Icons.info_outline,
      ),
      BannerTone.warning => (
        const Color(0xFFFFF4E5),
        AppColors.warning,
        Icons.warning_amber_rounded,
      ),
      BannerTone.danger => (
        scheme.errorContainer,
        scheme.onErrorContainer,
        Icons.error_outline,
      ),
    };
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon ?? defaultIcon, color: fg, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: TextStyle(color: fg, height: 1.35)),
          ),
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String? message, actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final msg = message;
    final label = actionLabel;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 36,
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Icon(icon, size: 36, color: theme.colorScheme.primary),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (msg != null) ...[
              const SizedBox(height: 6),
              Text(
                msg,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textMuted),
              ),
            ],
            if (label != null && onAction != null) ...[
              const SizedBox(height: 16),
              FilledButton(onPressed: onAction, child: Text(label)),
            ],
          ],
        ),
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final iconData = icon;
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: loading ? null : onPressed,
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (iconData != null) ...[
                    Icon(iconData, size: 20),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class DetailRow extends StatelessWidget {
  const DetailRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label, value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.textMuted),
          const SizedBox(width: 8),
          SizedBox(
            width: 128,
            child: Text(
              label,
              style: const TextStyle(color: AppColors.textMuted),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(28),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

IconData departmentIcon(String key) => switch (key) {
  'internal' => Icons.medical_services_outlined,
  'heart' => Icons.favorite_outline,
  'endocrine' => Icons.water_drop_outlined,
  'neuro' => Icons.psychology_outlined,
  'child' => Icons.child_care_outlined,
  'women' => Icons.pregnant_woman,
  'surgery' => Icons.healing_outlined,
  'trauma' => Icons.accessible_outlined,
  'eye' => Icons.visibility_outlined,
  'ent' => Icons.hearing,
  'skin' => Icons.spa_outlined,
  'dental' => Icons.mood_outlined,
  'traditional' => Icons.eco_outlined,
  _ => Icons.local_hospital_outlined,
};

class DoctorAvatar extends StatelessWidget {
  const DoctorAvatar({super.key, required this.doctor, this.radius = 28});

  final Doctor doctor;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CircleAvatar(
      radius: radius,
      backgroundColor: scheme.primaryContainer,
      child: Text(
        doctor.initials,
        style: TextStyle(
          color: scheme.onPrimaryContainer,
          fontWeight: FontWeight.w700,
          fontSize: radius * 0.6,
        ),
      ),
    );
  }
}

class InfoTag extends StatelessWidget {
  const InfoTag({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: scheme.onSecondaryContainer),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 11.5,
              color: scheme.onSecondaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}

class DoctorCard extends StatelessWidget {
  const DoctorCard({
    super.key,
    required this.doctor,
    required this.onTap,
    this.showDepartment = false,
  });

  final Doctor doctor;
  final VoidCallback onTap;
  final bool showDepartment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DoctorAvatar(doctor: doctor),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  doctor.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  showDepartment ? doctor.department.name : doctor.specialty,
                  style: const TextStyle(color: AppColors.textMuted),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    InfoTag(icon: Icons.verified_outlined, text: doctor.rank),
                    InfoTag(
                      icon: Icons.work_outline,
                      text: '${doctor.experienceYears} жил',
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 14,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${doctor.daysLabel} • ${doctor.hoursLabel}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}

class DateStrip extends StatelessWidget {
  const DateStrip({
    super.key,
    required this.days,
    required this.selected,
    required this.isEnabled,
    required this.onSelected,
  });

  final List<DateTime> days;
  final DateTime? selected;
  final bool Function(DateTime day) isEnabled;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sel = selected;
    return SizedBox(
      height: 86,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: days.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final day = days[index];
          final enabled = isEnabled(day);
          final isSelected = sel != null && MnDate.isSameDay(sel, day);
          final Color bg = isSelected
              ? scheme.primary
              : (enabled ? Colors.white : AppColors.muted);
          final Color fg = isSelected
              ? scheme.onPrimary
              : (enabled ? Colors.black87 : Colors.black38);
          return Material(
            color: bg,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: isSelected ? scheme.primary : scheme.outlineVariant,
              ),
            ),
            child: InkWell(
              onTap: enabled ? () => onSelected(day) : null,
              child: SizedBox(
                width: 64,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      MnDate.isSameDay(day, DateTime.now())
                          ? 'Өнөөдөр'
                          : MnDate.weekdayShort(day),
                      style: TextStyle(fontSize: 12, color: fg),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${day.day}',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: fg,
                      ),
                    ),
                    Text(
                      enabled ? MnDate.month(day) : 'Амралт',
                      style: TextStyle(fontSize: 11, color: fg),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class SlotGrid extends StatelessWidget {
  const SlotGrid({
    super.key,
    required this.slots,
    required this.selected,
    required this.onSelected,
  });

  final List<TimeSlot> slots;
  final TimeSlot? selected;
  final ValueChanged<TimeSlot> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 8.0;
        const columns = 4;
        final width =
            ((constraints.maxWidth - spacing * (columns - 1)) / columns)
                .floorToDouble();
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final slot in slots)
              Builder(
                builder: (context) {
                  final isSelected = selected?.start == slot.start;
                  final enabled = slot.available;
                  final Color bg = isSelected
                      ? scheme.primary
                      : (enabled ? Colors.white : AppColors.muted);
                  final Color fg = isSelected
                      ? scheme.onPrimary
                      : (enabled ? scheme.primary : Colors.black38);
                  final Color border = isSelected
                      ? scheme.primary
                      : (enabled ? scheme.outlineVariant : Colors.transparent);
                  return SizedBox(
                    width: width,
                    height: 44,
                    child: Material(
                      color: bg,
                      clipBehavior: Clip.antiAlias,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: border),
                      ),
                      child: InkWell(
                        onTap: enabled ? () => onSelected(slot) : null,
                        child: Center(
                          child: Text(
                            MnDate.time(slot.start),
                            style: TextStyle(
                              color: fg,
                              fontWeight: FontWeight.w600,
                              decoration: enabled
                                  ? null
                                  : TextDecoration.lineThrough,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        );
      },
    );
  }
}

class DateBadge extends StatelessWidget {
  const DateBadge({super.key, required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = scheme.onPrimaryContainer;
    return Container(
      width: 58,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(MnDate.month(date), style: TextStyle(fontSize: 11, color: fg)),
          Text(
            '${date.day}',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
          Text(
            MnDate.weekdayShort(date),
            style: TextStyle(fontSize: 11, color: fg),
          ),
        ],
      ),
    );
  }
}

class AppointmentCard extends StatelessWidget {
  const AppointmentCard({
    super.key,
    required this.appointment,
    this.compact = false,
    this.onTap,
    this.onCancel,
  });

  final Appointment appointment;
  final bool compact;
  final VoidCallback? onTap, onCancel;

  @override
  Widget build(BuildContext context) {
    final a = appointment;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final now = DateTime.now();
    final Color statusColor = a.status == AppointmentStatus.cancelled
        ? AppColors.danger
        : (a.isUpcomingAt(now) ? AppColors.success : Colors.blueGrey);

    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DateBadge(date: a.start),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      a.doctor.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      a.doctor.department.name,
                      style: const TextStyle(color: AppColors.textMuted),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.schedule, size: 16, color: scheme.primary),
                        const SizedBox(width: 4),
                        Text(
                          MnDate.timeRange(a.start, a.end),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusChip(label: a.statusLabelAt(now), color: statusColor),
            ],
          ),
          if (!compact) ...[
            const Divider(height: 24),
            DetailRow(
              icon: Icons.meeting_room,
              label: 'Өрөө',
              value: a.doctor.room,
            ),
            DetailRow(
              icon: Icons.confirmation_number,
              label: 'Дарааллын дугаар',
              value: '№ ${a.queueNumber}',
            ),
            DetailRow(
              icon: Icons.payments,
              label: 'Төлбөр',
              value: a.paymentType.label,
            ),
            if (a.reason.isNotEmpty)
              DetailRow(icon: Icons.notes, label: 'Шалтгаан', value: a.reason),
          ],
          if (onCancel != null)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onCancel,
                style: TextButton.styleFrom(foregroundColor: scheme.error),
                icon: const Icon(Icons.event_busy, size: 18),
                label: const Text('Захиалга цуцлах'),
              ),
            )
          else if (!compact && a.isUpcomingAt(now) && !a.canCancelAt(now))
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'Үзлэгт 2 цагаас бага хугацаа үлдсэн тул цуцлах бол эмнэлгийн бүртгэлд хандана уу.',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
            ),
        ],
      ),
    );
  }
}

// =============================================================================
// Нэвтрэх
// =============================================================================

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneCtrl = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final phone = Validators.normalizePhone(_phoneCtrl.text);
    final state = AppScope.read(context);
    final navigator = Navigator.of(context);
    setState(() => _sending = true);
    await state.requestOtp(phone);
    if (!mounted) return;
    setState(() => _sending = false);
    navigator.push(
      MaterialPageRoute<void>(builder: (_) => OtpScreen(phone: phone)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: CircleAvatar(
                      radius: 44,
                      backgroundColor: scheme.primaryContainer,
                      child: Icon(
                        Icons.local_hospital,
                        size: 48,
                        color: scheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    HospitalConfig.name,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Эмчийн цаг захиалах систем',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    'Утасны дугаараар нэвтрэх',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(8),
                    ],
                    decoration: inputDecoration(
                      'Утасны дугаар',
                      hint: "99******",
                      icon: Icons.phone_iphone,
                    ).copyWith(prefixText: '+976 '),
                    validator: Validators.phone,
                    onFieldSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Таны дугаарт 4 оронтой баталгаажуулах код илгээнэ.',
                    style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 20),
                  PrimaryButton(
                    label: 'Код авах',
                    loading: _sending,
                    onPressed: _submit,
                  ),
                  const SizedBox(height: 16),
                  const InfoBanner(
                    icon: Icons.science_outlined,
                    text:
                        'Туршилтын горим: дурын зөв дугаар (жишээ нь 99123456) оруулна уу.',
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () => demoAction(
                      context,
                      'Утсан дээр ${HospitalConfig.emergencyPhone} руу залгана (DartPad дээр боломжгүй).',
                    ),
                    child: const InfoBanner(
                      tone: BannerTone.danger,
                      icon: Icons.warning_amber_rounded,
                      text:
                          'Яаралтай тусламж хэрэгтэй бол аппаар цаг захиалахгүйгээр '
                          '${HospitalConfig.emergencyPhone} дугаарт шууд залгана уу.',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key, required this.phone});

  final String phone;

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _codeCtrl = TextEditingController();
  Timer? _timer;
  int _secondsLeft = 60;
  bool _verifying = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _codeCtrl.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _secondsLeft = 60;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() {
        _secondsLeft--;
        if (_secondsLeft <= 0) t.cancel();
      });
    });
  }

  Future<void> _verify() async {
    if (_verifying) return;
    final code = _codeCtrl.text.trim();
    if (code.length != 4) {
      setState(() => _error = '4 оронтой код оруулна уу');
      return;
    }
    final state = AppScope.read(context);
    final navigator = Navigator.of(context);
    setState(() {
      _verifying = true;
      _error = null;
    });
    final ok = await state.verifyOtp(widget.phone, code);
    if (!mounted) return;
    if (ok) {
      navigator.popUntil((route) => route.isFirst);
    } else {
      setState(() {
        _verifying = false;
        _error = 'Код буруу байна. Дахин оролдоно уу.';
      });
    }
  }

  Future<void> _resend() async {
    final messenger = ScaffoldMessenger.of(context);
    await AppScope.read(context).requestOtp(widget.phone);
    if (!mounted) return;
    setState(_startTimer);
    messenger.showSnackBar(const SnackBar(content: Text('Код дахин илгээлээ')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Баталгаажуулах')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'Код оруулах',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '+976 ${widget.phone} дугаарт илгээсэн 4 оронтой кодыг оруулна уу.',
            style: const TextStyle(color: AppColors.textMuted),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _codeCtrl,
            autofocus: true,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            maxLength: 4,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: const TextStyle(
              fontSize: 28,
              letterSpacing: 16,
              fontWeight: FontWeight.w700,
            ),
            decoration: InputDecoration(
              counterText: '',
              hintText: '••••',
              errorText: _error,
              filled: true,
              fillColor: Colors.white,
              border: const OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
            ),
            onChanged: (value) {
              if (value.length == 4) _verify();
            },
          ),
          const SizedBox(height: 12),
          const InfoBanner(
            icon: Icons.science_outlined,
            text:
                'Туршилтын горим: SMS илгээгдэхгүй. Код: ${MockRepository.demoOtp}',
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Баталгаажуулах',
            loading: _verifying,
            onPressed: _verify,
          ),
          const SizedBox(height: 12),
          Center(
            child: _secondsLeft > 0
                ? Text(
                    'Код дахин авах: $_secondsLeft сек',
                    style: const TextStyle(color: AppColors.textMuted),
                  )
                : TextButton(
                    onPressed: _resend,
                    child: const Text('Код дахин илгээх'),
                  ),
          ),
        ],
      ),
    );
  }
}

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key, this.editing = false});

  final bool editing;

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _lastName;
  late final TextEditingController _firstName;
  late final TextEditingController _register;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = AppScope.read(context).patient;
    _lastName = TextEditingController(text: p?.lastName ?? '');
    _firstName = TextEditingController(text: p?.firstName ?? '');
    _register = TextEditingController(text: p?.register ?? '');
  }

  @override
  void dispose() {
    _lastName.dispose();
    _firstName.dispose();
    _register.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final state = AppScope.read(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    await state.saveProfile(
      lastName: _lastName.text.trim(),
      firstName: _firstName.text.trim(),
      register: Validators.normalizeRegister(_register.text),
    );
    if (widget.editing) {
      navigator.pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Мэдээлэл хадгалагдлаа')),
      );
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = AppScope.of(context);
    final birth = Validators.birthDate(_register.text);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.editing ? 'Хувийн мэдээлэл' : 'Бүртгэл үүсгэх'),
        actions: [
          if (!widget.editing)
            TextButton(onPressed: state.logout, child: const Text('Гарах')),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (!widget.editing) ...[
              Text(
                'Таны мэдээлэл',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Эмнэлгийн бүртгэлд шаардлагатай мэдээллээ үнэн зөв оруулна уу.',
                style: TextStyle(color: AppColors.textMuted),
              ),
              const SizedBox(height: 20),
            ],
            TextFormField(
              initialValue: '+976 ${state.phone ?? ''}',
              enabled: false,
              decoration: inputDecoration(
                'Утасны дугаар',
                icon: Icons.phone_iphone,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _lastName,
              decoration: inputDecoration(
                'Овог',
                hint: 'Таны овог ',
                icon: Icons.badge_outlined,
              ),
              validator: (v) => Validators.name(v, 'Овог'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _firstName,
              decoration: inputDecoration(
                'Нэр',
                hint: 'Таны нэр',
                icon: Icons.person_outline,
              ),
              validator: (v) => Validators.name(v, 'Нэр'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _register,
              maxLength: 10,
              textCapitalization: TextCapitalization.characters,
              decoration:
                  inputDecoration(
                    'Регистрийн дугаар',
                    hint: '**12345678',
                    icon: Icons.credit_card,
                  ).copyWith(
                    helperText: birth == null
                        ? null
                        : 'Төрсөн огноо: ${MnDate.numeric(birth)}',
                  ),
              validator: Validators.register,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            const InfoBanner(
              icon: Icons.lock_outline,
              text:
                  'Таны мэдээлэл зөвхөн эмнэлгийн бүртгэл, цаг захиалгад ашиглагдана.',
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: widget.editing ? 'Хадгалах' : 'Үргэлжлүүлэх',
              loading: _saving,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// Үндсэн хүрээ ба нүүр хуудас
// =============================================================================

class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final count = state.upcoming.length;
    return Scaffold(
      body: IndexedStack(
        index: state.tab,
        children: const [HomeScreen(), MyAppointmentsScreen(), ProfileScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: state.tab,
        onDestinationSelected: state.setTab,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Нүүр',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: count > 0,
              label: Text('$count'),
              child: const Icon(Icons.event_note_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: count > 0,
              label: Text('$count'),
              child: const Icon(Icons.event_note),
            ),
            label: 'Миний цаг',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Профайл',
          ),
        ],
      ),
    );
  }
}

void push(BuildContext context, Widget screen) {
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final Future<List<Department>> _departments;

  @override
  void initState() {
    super.initState();
    _departments = AppScope.read(context).repo.getDepartments();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final next = state.next;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Сайн байна уу,',
                        style: TextStyle(color: AppColors.textMuted),
                      ),
                      Text(
                        state.patient?.firstName ?? '',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Text(
                        HospitalConfig.name,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                CircleAvatar(
                  radius: 24,
                  backgroundColor: scheme.primaryContainer,
                  child: Icon(Icons.local_hospital, color: scheme.primary),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Material(
              color: scheme.primary,
              borderRadius: BorderRadius.circular(20),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => push(context, const DepartmentsScreen()),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Эмчийн цаг захиалах',
                              style: TextStyle(
                                color: scheme.onPrimary,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Тасаг, эмчээ сонгоод өөрт тохирох цагаа захиална уу',
                              style: TextStyle(
                                color: scheme.onPrimary,
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: scheme.onPrimary,
                        child: Icon(
                          Icons.calendar_month,
                          color: scheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (next != null) ...[
              SectionTitle(
                'Удахгүй болох үзлэг • ${MnDate.relativeDay(next.start)}',
                actionLabel: 'Бүгд',
                onAction: () => state.setTab(1),
              ),
              AppointmentCard(
                appointment: next,
                compact: true,
                onTap: () => state.setTab(1),
              ),
            ],
            const SectionTitle('Түргэн үйлдэл'),
            Row(
              children: [
                _QuickAction(
                  icon: Icons.search,
                  label: 'Эмч хайх',
                  onTap: () => push(context, const DoctorsScreen()),
                ),
                _QuickAction(
                  icon: Icons.event_note,
                  label: 'Миний цаг',
                  onTap: () => state.setTab(1),
                ),
                _QuickAction(
                  icon: Icons.info_outline,
                  label: 'Эмнэлгийн мэдээлэл',
                  onTap: () => push(context, const HospitalInfoScreen()),
                ),
                _QuickAction(
                  icon: Icons.call,
                  label: 'Яаралтай ${HospitalConfig.emergencyPhone}',
                  color: AppColors.danger,
                  onTap: () => demoAction(
                    context,
                    'Утсан дээр ${HospitalConfig.emergencyPhone} руу залгана (DartPad дээр боломжгүй).',
                  ),
                ),
              ],
            ),
            SectionTitle(
              'Тасгууд',
              actionLabel: 'Бүгдийг харах',
              onAction: () => push(context, const DepartmentsScreen()),
            ),
            FutureBuilder<List<Department>>(
              future: _departments,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                final items = snapshot.data!.take(6).toList();
                return GridView.count(
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 0.9,
                  children: [
                    for (final d in items)
                      AppCard(
                        padding: const EdgeInsets.all(10),
                        onTap: () =>
                            push(context, DoctorsScreen(department: d)),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: scheme.primaryContainer,
                              child: Icon(
                                departmentIcon(d.iconKey),
                                color: scheme.primary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              d.shortName,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 20),
            const InfoBanner(
              icon: Icons.lightbulb_outline,
              text:
                  'Үзлэгийн цагаасаа 15 минутын өмнө ирж, иргэний үнэмлэх болон өрхийн эрүүл '
                  'мэндийн төвийн илгээх бичгээ (байгаа бол) авчирна уу.',
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: AppCard(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
          onTap: onTap,
          child: Column(
            children: [
              Icon(
                icon,
                size: 28,
                color: color ?? Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 34,
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// Тасаг, эмч
// =============================================================================

class DepartmentsScreen extends StatefulWidget {
  const DepartmentsScreen({super.key});

  @override
  State<DepartmentsScreen> createState() => _DepartmentsScreenState();
}

class _DepartmentsScreenState extends State<DepartmentsScreen> {
  late final Future<List<Department>> _future;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _future = AppScope.read(context).repo.getDepartments();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Тасаг сонгох')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              decoration: inputDecoration(
                'Тасаг, өвчний нэрээр хайх',
                icon: Icons.search,
              ),
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Department>>(
              future: _future,
              builder: (context, snapshot) {
                if (!snapshot.hasData)
                  return const Center(child: CircularProgressIndicator());
                final items = snapshot.data!
                    .where(
                      (d) =>
                          _query.isEmpty ||
                          d.name.toLowerCase().contains(_query) ||
                          d.description.toLowerCase().contains(_query),
                    )
                    .toList();
                if (items.isEmpty) {
                  return const EmptyState(
                    icon: Icons.search_off,
                    title: 'Илэрц олдсонгүй',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: items.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final d = items[index];
                    return AppCard(
                      padding: const EdgeInsets.all(14),
                      onTap: () => push(context, DoctorsScreen(department: d)),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: scheme.primaryContainer,
                            child: Icon(
                              departmentIcon(d.iconKey),
                              color: scheme.primary,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  d.name,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  d.description,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.place_outlined,
                                      size: 14,
                                      color: AppColors.textMuted,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      d.location,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class DoctorsScreen extends StatefulWidget {
  const DoctorsScreen({super.key, this.department});

  final Department? department;

  @override
  State<DoctorsScreen> createState() => _DoctorsScreenState();
}

class _DoctorsScreenState extends State<DoctorsScreen> {
  late final Future<List<Doctor>> _future;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _future = AppScope.read(
      context,
    ).repo.getDoctors(departmentId: widget.department?.id);
  }

  @override
  Widget build(BuildContext context) {
    final department = widget.department;
    final all = department == null;
    return Scaffold(
      appBar: AppBar(title: Text(department?.name ?? 'Эмч хайх')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              decoration: inputDecoration(
                all ? 'Эмчийн нэр, мэргэжлээр хайх' : 'Эмчийн нэрээр хайх',
                icon: Icons.search,
              ),
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Doctor>>(
              future: _future,
              builder: (context, snapshot) {
                if (!snapshot.hasData)
                  return const Center(child: CircularProgressIndicator());
                final items = snapshot.data!
                    .where(
                      (d) =>
                          _query.isEmpty ||
                          d.name.toLowerCase().contains(_query) ||
                          d.specialty.toLowerCase().contains(_query) ||
                          d.department.name.toLowerCase().contains(_query),
                    )
                    .toList();
                if (items.isEmpty) {
                  return const EmptyState(
                    icon: Icons.person_search_outlined,
                    title: 'Эмч олдсонгүй',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: items.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 10),
                  itemBuilder: (context, index) => DoctorCard(
                    doctor: items[index],
                    showDepartment: all,
                    onTap: () =>
                        push(context, DoctorDetailScreen(doctor: items[index])),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// Өдөр, цаг сонгох
// =============================================================================

class DoctorDetailScreen extends StatefulWidget {
  const DoctorDetailScreen({super.key, required this.doctor});

  final Doctor doctor;

  @override
  State<DoctorDetailScreen> createState() => _DoctorDetailScreenState();
}

class _DoctorDetailScreenState extends State<DoctorDetailScreen> {
  late final List<DateTime> _days;
  DateTime? _day;
  TimeSlot? _slot;
  Future<List<TimeSlot>>? _slots;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final today = MnDate.dateOnly(now);
    _days = List.generate(
      14,
      (i) => DateTime(today.year, today.month, today.day + i),
    );
    final d = widget.doctor;
    for (final day in _days) {
      if (!d.worksOn(day)) continue;
      final todayOver =
          MnDate.isSameDay(day, now) &&
          now.hour * 60 + now.minute >= d.dayEnd - d.slotMinutes;
      if (todayOver) continue;
      _select(day);
      break;
    }
  }

  void _select(DateTime day) {
    _day = day;
    _slot = null;
    _slots = AppScope.read(context).repo.getSlots(widget.doctor, day);
  }

  Future<void> _continue() async {
    final slot = _slot;
    final day = _day;
    if (slot == null || day == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BookingConfirmScreen(doctor: widget.doctor, slot: slot),
      ),
    );
    if (!mounted) return;
    setState(() => _select(day));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final d = widget.doctor;
    final slot = _slot;
    return Scaffold(
      appBar: AppBar(title: const Text('Цаг сонгох')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      DoctorAvatar(doctor: d, radius: 34),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              d.name,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(d.specialty),
                            Text(
                              d.department.name,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _Stat(
                        label: 'Туршлага',
                        value: '${d.experienceYears} жил',
                      ),
                      _Stat(label: 'Өрөө', value: d.room),
                      _Stat(
                        label: 'Зэрэг',
                        value: d.rank.replaceAll(' зэргийн эмч', ''),
                      ),
                    ],
                  ),
                  if (d.bio.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(d.bio, style: const TextStyle(height: 1.35)),
                  ],
                  const SizedBox(height: 10),
                  Text(
                    'Хуваарь: ${d.daysLabel} • ${d.hoursLabel} (цайны цаг 12:30–13:30)',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: SectionTitle('Өдөр сонгох'),
          ),
          DateStrip(
            days: _days,
            selected: _day,
            isEnabled: d.worksOn,
            onSelected: (day) => setState(() => _select(day)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Цаг сонгох',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Text(
                  'Зураастай = захиалагдсан',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _buildSlots(),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: PrimaryButton(
            label: slot == null
                ? 'Цаг сонгоно уу'
                : '${MnDate.monthDay(slot.start)}, ${MnDate.time(slot.start)} — Үргэлжлүүлэх',
            onPressed: slot == null ? null : _continue,
          ),
        ),
      ),
    );
  }

  Widget _buildSlots() {
    final future = _slots;
    if (future == null) {
      return const InfoBanner(
        tone: BannerTone.warning,
        text: 'Энэ эмч ойрын 14 хоногт хүлээн авах хуваарьгүй.',
      );
    }
    return FutureBuilder<List<TimeSlot>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final slots = snapshot.data ?? const <TimeSlot>[];
        if (slots.isEmpty)
          return const InfoBanner(text: 'Энэ өдөр эмч хүлээн авахгүй.');
        final morning = slots.where((s) => s.start.hour < 13).toList();
        final afternoon = slots.where((s) => s.start.hour >= 13).toList();
        void onPick(TimeSlot s) => setState(() => _slot = s);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!slots.any((s) => s.available)) ...[
              const InfoBanner(
                tone: BannerTone.warning,
                text: 'Энэ өдрийн сул цаг дууссан байна. Өөр өдөр сонгоно уу.',
              ),
              const SizedBox(height: 12),
            ],
            if (morning.isNotEmpty) ...[
              const _GroupLabel(icon: Icons.wb_sunny_outlined, text: 'Өглөө'),
              SlotGrid(slots: morning, selected: _slot, onSelected: onPick),
              const SizedBox(height: 16),
            ],
            if (afternoon.isNotEmpty) ...[
              const _GroupLabel(
                icon: Icons.brightness_6_outlined,
                text: 'Үдээс хойш',
              ),
              SlotGrid(slots: afternoon, selected: _slot, onSelected: onPick),
            ],
          ],
        );
      },
    );
  }
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.textMuted),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label, value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: AppColors.muted,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// Баталгаажуулах, амжилттай
// =============================================================================

class BookingConfirmScreen extends StatefulWidget {
  const BookingConfirmScreen({
    super.key,
    required this.doctor,
    required this.slot,
  });

  final Doctor doctor;
  final TimeSlot slot;

  @override
  State<BookingConfirmScreen> createState() => _BookingConfirmScreenState();
}

class _BookingConfirmScreenState extends State<BookingConfirmScreen> {
  final _reason = TextEditingController();
  PaymentType _payment = PaymentType.insurance;
  bool _hasReferral = false;
  bool _submitting = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _submit(Patient patient) async {
    final state = AppScope.read(context);
    final navigator = Navigator.of(context);
    setState(() => _submitting = true);
    try {
      final appointment = await state.book(
        BookingRequest(
          patient: patient,
          doctor: widget.doctor,
          slot: widget.slot,
          reason: _reason.text,
          paymentType: _payment,
          hasReferral: _payment == PaymentType.insurance && _hasReferral,
        ),
      );
      if (!mounted) return;
      navigator.pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => BookingSuccessScreen(appointment: appointment),
        ),
      );
    } on BookingException catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          icon: const Icon(Icons.event_busy),
          title: const Text('Захиалга амжилтгүй'),
          content: Text(e.message),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Ойлголоо'),
            ),
          ],
        ),
      );
      if (!mounted) return;
      navigator
          .pop(); // цаг сонгох дэлгэц рүү буцаж, шинэчлэгдсэн цагийг харуулна
    }
  }

  @override
  Widget build(BuildContext context) {
    final patient = AppScope.of(context).patient;
    final d = widget.doctor;
    final s = widget.slot;
    if (patient == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Эхлээд бүртгэлээ бөглөнө үү.')),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Захиалга баталгаажуулах')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          AppCard(
            child: Column(
              children: [
                Row(
                  children: [
                    DoctorAvatar(doctor: d, radius: 26),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            d.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            d.department.name,
                            style: const TextStyle(color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24),
                DetailRow(
                  icon: Icons.event,
                  label: 'Өдөр',
                  value: MnDate.full(s.start),
                ),
                DetailRow(
                  icon: Icons.schedule,
                  label: 'Цаг',
                  value: MnDate.timeRange(s.start, s.end),
                ),
                DetailRow(
                  icon: Icons.meeting_room,
                  label: 'Өрөө',
                  value: d.room,
                ),
                DetailRow(
                  icon: Icons.confirmation_number,
                  label: 'Дарааллын дугаар',
                  value: '№ ${s.queueNumber}',
                ),
              ],
            ),
          ),
          const SectionTitle('Үйлчлүүлэгч'),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                CircleAvatar(child: Text(patient.initials)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        patient.fullName,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        'РД: ${patient.register} • +976 ${patient.phone}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SectionTitle('Үзүүлэх шалтгаан (заавал биш)'),
          TextField(
            controller: _reason,
            maxLines: 3,
            maxLength: 200,
            decoration: inputDecoration(
              'Зовиураа товч бичнэ үү',
              hint: 'Жишээ нь: толгой өвдөх, даралт ихсэх',
            ),
          ),
          const SectionTitle('Төлбөрийн хэлбэр'),
          SegmentedButton<PaymentType>(
            segments: const [
              ButtonSegment(
                value: PaymentType.insurance,
                icon: Icon(Icons.health_and_safety_outlined),
                label: Text('Даатгалаар'),
              ),
              ButtonSegment(
                value: PaymentType.paid,
                icon: Icon(Icons.payments_outlined),
                label: Text('Төлбөртэй'),
              ),
            ],
            selected: <PaymentType>{_payment},
            onSelectionChanged: (selection) =>
                setState(() => _payment = selection.first),
          ),
          if (_payment == PaymentType.insurance) ...[
            const SizedBox(height: 8),
            CheckboxListTile(
              value: _hasReferral,
              onChanged: (v) => setState(() => _hasReferral = v ?? false),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: const Text('Өрхийн эрүүл мэндийн төвийн илгээх бичигтэй'),
            ),
            if (!_hasReferral)
              const InfoBanner(
                tone: BannerTone.warning,
                text:
                    'Эрүүл мэндийн даатгалаар үзүүлэхэд өрхийн эрүүл мэндийн төвийн илгээх бичиг '
                    'шаардлагатай байж болно. Илгээх бичиггүй бол үзлэг төлбөртэй байж болохыг анхаарна уу.',
              ),
          ],
          const SizedBox(height: 16),
          const InfoBanner(
            text:
                'Үзлэгээс 2 цагийн өмнө хүртэл захиалгаа аппаас цуцлах боломжтой.',
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: PrimaryButton(
            label: 'Захиалга баталгаажуулах',
            icon: Icons.check_circle_outline,
            loading: _submitting,
            onPressed: () => _submit(patient),
          ),
        ),
      ),
    );
  }
}

class BookingSuccessScreen extends StatelessWidget {
  const BookingSuccessScreen({super.key, required this.appointment});

  final Appointment appointment;

  void _goTo(BuildContext context, int tab) {
    AppScope.read(context).setTab(tab);
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final a = appointment;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 32, 20, 24),
          children: [
            const Center(
              child: CircleAvatar(
                radius: 44,
                backgroundColor: Color(0xFFE6F4EA),
                child: Icon(
                  Icons.check_rounded,
                  size: 56,
                  color: AppColors.success,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Цаг амжилттай захиалагдлаа!',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${MnDate.full(a.start)}, ${MnDate.time(a.start)}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textMuted),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 18),
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Text(
                    'Таны дарааллын дугаар',
                    style: TextStyle(color: scheme.onPrimaryContainer),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '№ ${a.queueNumber}',
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: scheme.onPrimaryContainer,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            AppCard(
              child: Column(
                children: [
                  DetailRow(
                    icon: Icons.person,
                    label: 'Эмч',
                    value: a.doctor.name,
                  ),
                  DetailRow(
                    icon: Icons.local_hospital,
                    label: 'Тасаг',
                    value: a.doctor.department.name,
                  ),
                  DetailRow(
                    icon: Icons.schedule,
                    label: 'Цаг',
                    value: MnDate.timeRange(a.start, a.end),
                  ),
                  DetailRow(
                    icon: Icons.meeting_room,
                    label: 'Өрөө',
                    value: a.doctor.room,
                  ),
                  DetailRow(
                    icon: Icons.payments,
                    label: 'Төлбөр',
                    value: a.paymentType.label,
                  ),
                ],
              ),
            ),
            const SectionTitle('Санамж'),
            const _Bullet(
              'Үзлэгээс 15 минутын өмнө ирж, бүртгэлд бүртгүүлнэ үү.',
            ),
            const _Bullet('Иргэний үнэмлэхээ авчирна уу.'),
            if (a.paymentType == PaymentType.insurance && a.hasReferral)
              const _Bullet(
                'Өрхийн эрүүл мэндийн төвийн илгээх бичгээ авчирна уу.',
              ),
            const _Bullet(
              'Өмнөх шинжилгээний хариу, ууж буй эмийн жагсаалт байвал авчирна уу.',
            ),
            const _Bullet(
              'Ирэх боломжгүй болвол захиалгаа цуцалж, цагийг бусдад чөлөөлнө үү.',
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Миний цаг харах',
              icon: Icons.event_note,
              onPressed: () => _goTo(context, 1),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 48,
              child: OutlinedButton(
                onPressed: () => _goTo(context, 0),
                child: const Text('Нүүр хуудас'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(
              Icons.check_circle_outline,
              size: 18,
              color: AppColors.success,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(height: 1.35))),
        ],
      ),
    );
  }
}

// =============================================================================
// Миний цаг, профайл, эмнэлгийн мэдээлэл
// =============================================================================

class MyAppointmentsScreen extends StatelessWidget {
  const MyAppointmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final upcoming = state.upcoming;
    final history = state.history;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Миний цаг захиалга'),
          bottom: TabBar(
            tabs: [
              Tab(text: 'Удахгүй (${upcoming.length})'),
              Tab(text: 'Өмнөх (${history.length})'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _AppointmentList(
              items: upcoming,
              allowCancel: true,
              empty: EmptyState(
                icon: Icons.event_available,
                title: 'Удахгүй болох захиалга алга',
                message: 'Эмчийн цаг захиалахын тулд тасгаа сонгоно уу.',
                actionLabel: 'Цаг захиалах',
                onAction: () => push(context, const DepartmentsScreen()),
              ),
            ),
            _AppointmentList(
              items: history,
              allowCancel: false,
              empty: const EmptyState(
                icon: Icons.history,
                title: 'Өмнөх захиалга алга',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppointmentList extends StatelessWidget {
  const _AppointmentList({
    required this.items,
    required this.allowCancel,
    required this.empty,
  });

  final List<Appointment> items;
  final bool allowCancel;
  final Widget empty;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return ListView(children: [empty]);
    final now = DateTime.now();
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: items.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final a = items[index];
        return AppointmentCard(
          appointment: a,
          onCancel: allowCancel && a.canCancelAt(now)
              ? () => _confirmCancel(context, a)
              : null,
        );
      },
    );
  }

  Future<void> _confirmCancel(BuildContext context, Appointment a) async {
    final state = AppScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Захиалга цуцлах уу?'),
        content: Text(
          'Эмч: ${a.doctor.name}\n'
          'Огноо: ${MnDate.full(a.start)}\n'
          'Цаг: ${MnDate.timeRange(a.start, a.end)}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Үгүй'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            child: const Text('Тийм, цуцлах'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await state.cancel(a);
      messenger.showSnackBar(
        const SnackBar(content: Text('Захиалга цуцлагдлаа')),
      );
    } on BookingException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final state = AppScope.read(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Системээс гарах уу?'),
        content: const Text(
          'Туршилтын горимд таны захиалгууд санах ойд үлдэнэ.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Болих'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Гарах'),
          ),
        ],
      ),
    );
    if (ok == true) state.logout();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = state.patient;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Профайл')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          AppCard(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: scheme.primaryContainer,
                  child: Text(
                    p?.initials ?? '?',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p?.fullName ?? '',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '+976 ${p?.phone ?? ''}',
                        style: const TextStyle(color: AppColors.textMuted),
                      ),
                      Text(
                        'РД: ${p?.register ?? ''}',
                        style: const TextStyle(color: AppColors.textMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: const Text('Хувийн мэдээлэл засах'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () =>
                      push(context, const ProfileSetupScreen(editing: true)),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.local_hospital_outlined),
                  title: const Text('Эмнэлгийн мэдээлэл'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => push(context, const HospitalInfoScreen()),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.call, color: scheme.error),
                  title: const Text('Яаралтай тусламж'),
                  subtitle: const Text(
                    '${HospitalConfig.emergencyPhone} — 24 цаг',
                  ),
                  onTap: () => demoAction(
                    context,
                    'Утсан дээр ${HospitalConfig.emergencyPhone} руу залгана (DartPad дээр боломжгүй).',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 50,
            child: OutlinedButton.icon(
              onPressed: () => _logout(context),
              style: OutlinedButton.styleFrom(foregroundColor: scheme.error),
              icon: const Icon(Icons.logout),
              label: const Text('Гарах'),
            ),
          ),
        ],
      ),
    );
  }
}

class HospitalInfoScreen extends StatelessWidget {
  const HospitalInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Эмнэлгийн мэдээлэл')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          AppCard(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: scheme.primaryContainer,
                  child: Icon(
                    Icons.local_hospital,
                    size: 30,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        HospitalConfig.name,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text('${HospitalConfig.foundedYear} онд байгуулагдсан'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.location_on_outlined),
                  title: const Text('Хаяг'),
                  subtitle: const Text(HospitalConfig.address),
                  trailing: const Icon(Icons.map_outlined),
                  onTap: () =>
                      demoAction(context, 'Утсан дээр газрын зураг нээгдэнэ.'),
                ),
                const Divider(height: 1),
                const ListTile(
                  leading: Icon(Icons.schedule),
                  title: Text('Амбулаторийн цагийн хуваарь'),
                  subtitle: Text(HospitalConfig.workingHours),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.call, color: scheme.error),
                  title: const Text('Түргэн тусламж'),
                  subtitle: const Text(
                    '${HospitalConfig.emergencyPhone} — 24 цаг',
                  ),
                  onTap: () => demoAction(
                    context,
                    'Утсан дээр ${HospitalConfig.emergencyPhone} руу залгана (DartPad дээр боломжгүй).',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const InfoBanner(
            tone: BannerTone.danger,
            text:
                'Энэхүү апп нь яаралтай тусламжид зориулагдаагүй. Амь насанд аюултай нөхцөлд '
                '${HospitalConfig.emergencyPhone} дугаарт нэн даруй залгана уу.',
          ),
        ],
      ),
    );
  }
}

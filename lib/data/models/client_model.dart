import 'package:equatable/equatable.dart';

class Ward extends Equatable {
  final String name;
  final int voters;
  final int outreach;
  final int resolved;
  final int pending;

  const Ward({
    required this.name,
    required this.voters,
    required this.outreach,
    required this.resolved,
    required this.pending,
  });

  factory Ward.fromJson(Map<String, dynamic> j) => Ward(
        name: j['name'],
        voters: j['voters'],
        outreach: j['outreach'],
        resolved: j['resolved'],
        pending: j['pending'],
      );

  @override
  List<Object?> get props => [name, voters, outreach, resolved, pending];
}

class Client extends Equatable {
  final String id;
  final String name;
  final String constituency;
  final String region;
  final int totalVoters;
  final int totalBooths;
  final int outreach;
  final int resolved;
  final int pending;
  final int positive;
  final int neutral;
  final int negative;
  final List<Ward> wards;

  const Client({
    required this.id,
    required this.name,
    required this.constituency,
    required this.region,
    required this.totalVoters,
    required this.totalBooths,
    required this.outreach,
    required this.resolved,
    required this.pending,
    required this.positive,
    required this.neutral,
    required this.negative,
    required this.wards,
  });

  factory Client.fromJson(Map<String, dynamic> j) => Client(
        id: j['id'],
        name: j['name'],
        constituency: j['constituency'],
        region: j['region'],
        totalVoters: j['totalVoters'],
        totalBooths: j['totalBooths'],
        outreach: j['outreach'],
        resolved: j['resolved'],
        pending: j['pending'],
        positive: j['sentiment']['positive'],
        neutral: j['sentiment']['neutral'],
        negative: j['sentiment']['negative'],
        wards: (j['wards'] as List).map((w) => Ward.fromJson(w)).toList(),
      );

  @override
  List<Object?> get props => [id];
}

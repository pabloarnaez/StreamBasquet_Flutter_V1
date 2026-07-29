import 'package:equatable/equatable.dart';

class ConvocationPlayer extends Equatable {
  const ConvocationPlayer({
    required this.membershipId,
    required this.playerId,
    required this.shirtNumber,
    this.selected = true,
    this.isCaptain = false,
  });

  final String membershipId;
  final String playerId;
  final int? shirtNumber;
  final bool selected;
  final bool isCaptain;

  factory ConvocationPlayer.fromJson(Map<String, dynamic> json) =>
      ConvocationPlayer(
        membershipId: json['membershipId']?.toString() ?? '',
        playerId: json['playerId']?.toString() ?? '',
        shirtNumber: int.tryParse(json['shirtNumber']?.toString() ?? ''),
        selected: json['selected'] as bool? ?? true,
        isCaptain: json['isCaptain'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
    'membershipId': membershipId,
    'playerId': playerId,
    'shirtNumber': shirtNumber,
    'selected': selected,
    'isCaptain': isCaptain,
  };

  ConvocationPlayer copyWith({bool? selected, bool? isCaptain}) =>
      ConvocationPlayer(
        membershipId: membershipId,
        playerId: playerId,
        shirtNumber: shirtNumber,
        selected: selected ?? this.selected,
        isCaptain: isCaptain ?? this.isCaptain,
      );

  @override
  List<Object?> get props => [
    membershipId,
    playerId,
    shirtNumber,
    selected,
    isCaptain,
  ];
}

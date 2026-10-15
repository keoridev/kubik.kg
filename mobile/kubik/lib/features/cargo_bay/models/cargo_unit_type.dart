enum CargoUnitType {
  bags,
  boxes,
  rolls,
}

extension CargoUnitTypeX on CargoUnitType {
  String get title {
    switch (this) {
      case CargoUnitType.bags:
        return 'Мешки (Баулы)';
      case CargoUnitType.boxes:
        return 'Коробки WB';
      case CargoUnitType.rolls:
        return 'Рулоны ткани';
    }
  }

  String get shortTitle {
    switch (this) {
      case CargoUnitType.bags:
        return 'мешков';
      case CargoUnitType.boxes:
        return 'коробок';
      case CargoUnitType.rolls:
        return 'рулонов';
    }
  }

  int get unitsPerSlot {
    switch (this) {
      case CargoUnitType.bags:
        return 4; // до 4 мешков
      case CargoUnitType.boxes:
        return 6; // до 6 коробок 60×40×40
      case CargoUnitType.rolls:
        return 10; // до 10 рулонов
    }
  }

  String get slotCapacityDescription {
    switch (this) {
      case CargoUnitType.bags:
        return 'До 4 мешков • 1.5 м³';
      case CargoUnitType.boxes:
        return 'До 6 коробок (60×40×40)';
      case CargoUnitType.rolls:
        return 'До 10 рулонов ткани';
    }
  }

  double get volumePerSlotM3 => 1.5;
}

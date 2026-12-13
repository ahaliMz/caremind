import '../../../../core/l10n/l10n.dart';
import '../../domain/memory.dart';

String memoryCategoryLabel(AppLocalizations l10n, MemoryCategory? category) =>
    switch (category) {
      null => l10n.memoryCategoryGeneral,
      MemoryCategory.medicine => l10n.memoryCategoryMedicine,
      MemoryCategory.objectLocation => l10n.memoryCategoryObjectLocation,
      MemoryCategory.documentLocation => l10n.memoryCategoryDocumentLocation,
      MemoryCategory.appointment => l10n.memoryCategoryAppointment,
      MemoryCategory.person => l10n.memoryCategoryPerson,
      MemoryCategory.instruction => l10n.memoryCategoryInstruction,
      MemoryCategory.health => l10n.memoryCategoryHealth,
      MemoryCategory.family => l10n.memoryCategoryFamily,
      MemoryCategory.personalEvent => l10n.memoryCategoryPersonalEvent,
      MemoryCategory.other => l10n.memoryCategoryOther,
    };

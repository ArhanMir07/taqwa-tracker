// Removed unused cloud_firestore import to fix yellow line

class QuranPlanManager {
  static Map<String, int> getPagesForSalah({
    required int currentDay,
    required int salahIndex, // 0: Fajr, 1: Dhuhr, 2: Asr, 3: Maghrib, 4: Isha
    required int totalDays,
  }) {
    // Avoid division by zero
    int safeTotalDays = totalDays < 1 ? 30 : totalDays;

    const int totalPages = 604;
    int totalSlots = safeTotalDays * 5;
    
    // Calculate the absolute index of the current slot in the entire plan
    int globalSlotIndex = ((currentDay - 1) * 5) + salahIndex;

    // MATH: Exact float position of the start and end of this slot
    int startPage = ((globalSlotIndex * totalPages) / totalSlots).floor() + 1;
    int endPage = (((globalSlotIndex + 1) * totalPages) / totalSlots).floor();

    // Safety checks
    if (startPage > totalPages) startPage = totalPages;
    if (endPage > totalPages) endPage = totalPages;
    if (endPage < startPage) endPage = startPage - 1; 

    return {
      'start': startPage,
      'end': endPage,
      'count': (endPage - startPage + 1) < 0 ? 0 : (endPage - startPage + 1),
    };
  }

  static bool isDayComplete(Map<String, dynamic>? status) {
    if (status == null) return false;
    return status['Fajr'] == true &&
           status['Dhuhr'] == true &&
           status['Asr'] == true &&
           status['Maghrib'] == true &&
           status['Isha'] == true;
  }
}
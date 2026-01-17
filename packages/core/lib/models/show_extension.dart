import 'package:core/models/show.dart';
import 'package:core/models/show_metadata.dart';

extension ShowExtension on Show {
  List<String> get metaTags {
    return metadata
        .firstWhere((element) => element.type == ShowMetadataType.metaTags)
        .value
        .split(",")
        .map((e) => e.trim())
        .toList();
  }

  String? get thumbnail5x8 {
    return metadata.where((element) => element.type == ShowMetadataType.thumbnail5X8).firstOrNull?.value;
  }

  String? get thumbnail4x5 {
    return metadata.where((element) => element.type == ShowMetadataType.thumbnail4X5).firstOrNull?.value;
  }

  int? get finaleEpisodeSeq {
    return 3;
    // final val = metadata.where((element) => element.type == ShowMetadataType.seriesFinaleEpisode).firstOrNull?.value;
    // return val != null ? int.tryParse(val) : null;
  }

  String image(ShowMetadataType metadata) {
    String image = this.thumbnailUrl;
    if (this.metadata.isNotEmpty) {
      final imageData = this.metadata.where((element) => element.type == metadata);
      if (imageData.isNotEmpty) {
        image = imageData.first.value;
      }
    }
    return image;
  }
}

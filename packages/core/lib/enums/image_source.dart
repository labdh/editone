enum ImageSource {
  cloudinary,
  cloudflare,
  unknown;

  static ImageSource fromString(String source) {
    switch (source.toLowerCase()) {
      case 'cloudinary':
        return ImageSource.cloudinary;
      case 'cloudflare':
        return ImageSource.cloudflare;
      default:
        return ImageSource.unknown;
    }
  }
}

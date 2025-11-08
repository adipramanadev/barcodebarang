class barangmodel {
  String? bARANGID;
  String? bARANGNAME;
  String? bARANGIMAGE;
  String? bARANGPRICE;
  String? bARANGDESC;

  barangmodel(
      {this.bARANGID,
      this.bARANGNAME,
      this.bARANGIMAGE,
      this.bARANGPRICE,
      this.bARANGDESC});

  barangmodel.fromJson(Map<String, dynamic> json) {
    bARANGID = json['BARANG_ID'];
    bARANGNAME = json['BARANG_NAME'];
    bARANGIMAGE = json['BARANG_IMAGE'];
    bARANGPRICE = json['BARANG_PRICE'];
    bARANGDESC = json['BARANG_DESC'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['BARANG_ID'] = this.bARANGID;
    data['BARANG_NAME'] = this.bARANGNAME;
    data['BARANG_IMAGE'] = this.bARANGIMAGE;
    data['BARANG_PRICE'] = this.bARANGPRICE;
    data['BARANG_DESC'] = this.bARANGDESC;
    return data;
  }
}

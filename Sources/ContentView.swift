import SwiftUI
import AVKit

// Kanal Veri Modeli
struct TVKanali: Identifiable {
    let id = UUID()
    let isim: String
    let yayinURL: String
    let kategori: String
}

struct ContentView: View {
    // Örnek Ücretsiz Yayın Listesi (Kendi M3U8 veya MP4 linklerinizi ekleyebilirsiniz)
    @State private var kanallar: [TVKanali] = [
        TVKanali(isim: "TRT 1 (Örnek Akış)", yayinURL: "https://trt.com.tr", kategori: "Ulusal"),
        TVKanali(isim: "TRT Haber", yayinURL: "https://trt.com.tr", kategori: "Haber"),
        TVKanali(isim: "Örnek MP4 Video", yayinURL: "https://googleapis.com", kategori: "Test")
    ]
    
    @State private var seciliKanal: TVKanali?
    @State private var player: AVPlayer?
    @State private var yeniKanalAdi: String = ""
    @State private var yeniKanalURL: String = ""
    @State private var kanalEkleModalAcik: Bool = false

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Video Oynatıcı Alanı (Araç ekranı için geniş format)
                if let player = player {
                    VideoPlayer(player: player)
                        .frame(height: 240)
                        .background(Color.black)
                        .onAppear {
                            player.play()
                        }
                } else {
                    ZStack {
                        Color.black
                        Text("İzlemek için aşağıdan bir kanal seçin")
                            .foregroundColor(.white)
                            .font(.headline)
                    }
                    .frame(height: 240)
                }

                // Kanal Listesi
                List {
                    Section(header: Text("Kanallar ve Videolar")) {
                        ForEach(kanallar) { kanal in
                            Button(action: {
                                kanaliOynat(kanal)
                            }) {
                                HStack {
                                    Image(systemName: "play.tv.fill")
                                        .foregroundColor(.blue)
                                        .font(.title2)
                                    VStack(alignment: .leading) {
                                        Text(kanal.isim)
                                            .font(.headline)
                                            .foregroundColor(.primary)
                                        Text(kanal.kategori)
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                    Spacer()
                                    if seciliKanal?.id == kanal.id {
                                        Image(systemName: "waveform")
                                            .foregroundColor(.green)
                                    }
                                }
                                .padding(.vertical, 4)
                            }
                        }
                        .onDelete(perform: kanalSil)
                    }
                }
                .listStyle(InsetGroupedListStyle())
            }
            .navigationTitle("Araç TV Oynatıcı")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        kanalEkleModalAcik = true
                    }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                }
            }
            // Yeni Kanal / Link Ekleme Penceresi
            .sheet(isPresented: $kanalEkleModalAcik) {
                NavigationView {
                    Form {
                        Section(header: Text("Yeni Yayın Bilgileri")) {
                            TextField("Kanal veya Video Adı", text: $yeniKanalAdi)
                            TextField("M3U8 veya MP4 Linki", text: $yeniKanalURL)
                                .keyboardType(.URL)
                                .autocapitalization(.none)
                        }
                    }
                    .navigationTitle("Yayın Ekle")
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("İptal") { kanalEkleModalAcik = false }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Kaydet") {
                                if !yeniKanalAdi.isEmpty, !yeniKanalURL.isEmpty {
                                    let yeni = TVKanali(isim: yeniKanalAdi, yayinURL: yeniKanalURL, kategori: "Özel")
                                    kanallar.append(yeni)
                                    yeniKanalAdi = ""
                                    yeniKanalURL = ""
                                    kanalEkleModalAcik = false
                                }
                            }
                        }
                    }
                }
            }
        }
        .onAppear {
            arkaPlandaSesIzniAyarla()
        }
    }

    // Seçilen kanalı başlatma fonksiyonu
    private func kanaliOynat(_ kanal: TVKanali) {
        guard let url = URL(string: kanal.yayinURL) else { return }
        seciliKanal = kanal
        player?.pause()
        player = AVPlayer(url: url)
        player?.play()
    }

    // Listeden kanal silme
    private func kanalSil(at offsets: IndexSet) {
        kanallar.remove(atOffsets: offsets)
    }

    // Ekran kapansa veya araç ses sistemine bağlansa bile sesin kesilmemesi için ayar
    private func arkaPlandaSesIzniAyarla() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .moviePlayback)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Ses oturumu başlatılamadı: \(error)")
        }
    }
}

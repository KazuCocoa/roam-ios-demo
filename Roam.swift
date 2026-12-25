import SwiftUI
import WebKit

@main struct Roam: App {
  var body: some Scene {
    WindowGroup {
      Group {
        if ProcessInfo.processInfo.arguments.contains("-web") {
          WebTrip()
        } else {
          NativeTrip()
        }
      }
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .statusBarHidden()
        .preferredColorScheme(.light)
    }
  }
}
let ink = Color(red: 0.054, green: 0.19, blue: 0.2)
let jade = Color(red: 0.03, green: 0.40, blue: 0.36)
struct Panorama: View {
  var body: some View {
    Canvas { c, s in
      let w = s.width
      let h = s.height
      func pt(_ x: Double, _ y: Double) -> CGPoint { CGPoint(x: x * w, y: y * h) }
      func shape(_ color: Color, _ pts: [(Double, Double)]) {
        var p = Path()
        for (i, a) in pts.enumerated() {
          if i == 0 { p.move(to: pt(a.0, a.1)) } else { p.addLine(to: pt(a.0, a.1)) }
        }
        p.closeSubpath()
        c.fill(p, with: .color(color))
      }
      c.fill(
        Path(CGRect(origin: .zero, size: s)),
        with: .linearGradient(
          Gradient(colors: [
            Color(red: 1, green: 0.57, blue: 0.39), Color(red: 1, green: 0.89, blue: 0.65),
          ]), startPoint: .zero, endPoint: pt(0, 0.68)))
      let r = min(h * 0.21, 43)
      c.fill(
        Path(ellipseIn: CGRect(x: w * 0.68 - r, y: h * 0.32 - r, width: 2 * r, height: 2 * r)),
        with: .color(.init(red: 1, green: 0.95, blue: 0.76)))
      shape(jade.opacity(0.45), [(0, 0.47), (0.22, 0.56), (0.75, 0.44), (1, 0.34), (1, 1), (0, 1)])
      shape(ink, [(0, 0.7), (0.22, 0.46), (0.39, 0.18), (0.45, 0.18), (0.61, 0.47), (0.92, 0.72)])
      shape(jade, [(0.42, 0.18), (0.45, 0.18), (0.61, 0.47), (0.92, 0.72), (0.58, 0.69)])
      shape(
        .white,
        [
          (0.27, 0.38), (0.39, 0.18), (0.45, 0.18), (0.55, 0.36), (0.46, 0.30), (0.45, 0.42),
          (0.40, 0.31), (0.34, 0.39), (0.36, 0.31),
        ])
      shape(Color(red: 0.24, green: 0.66, blue: 0.66), [(0, 0.63), (1, 0.63), (1, 1), (0, 1)])
      for i in 0..<18 {
        let y = 0.65 + Double(i) * 0.018
        let x = 0.67 + 0.04 * sin(Double(i) * 13)
        shape(.white.opacity(0.56), [(x - 0.07, y), (x + 0.06, y), (x, y + 0.009)])
      }
      for k in [0.0, 1.0] {
        let f = 1 - 2 * k
        shape(ink, [(k, 0.49), (k + 0.18 * f, 0.66), (k + 0.38 * f, 0.74), (k, 0.76)])
        for i in 0..<14 {
          let x = k + f * Double(i) * 0.019
          let y = 0.56 + abs(x - k) * 0.58
          shape(
            ink,
            [(x - 0.028, y + 0.04), (x, y - 0.14 * abs(cos(Double(i)))), (x + 0.028, y + 0.04)])
        }
      }
      shape(ink, [(0, 0.78), (0.32, 0.92), (0.55, 0.99), (1, 0.83), (1, 1), (0, 1)])
    }
  }
}
struct Trip: View {
  @State var step = 0
  let titles = ["Find a day trip", "Choose a train", "Review your trip", "Trip booked!"]
  let labels = ["Lake Kawaguchi", "08:30 Express", "Confirm trip", "Start over"]
  var body: some View {
    VStack(alignment: .leading, spacing: 14) {
      HStack {
        Image(systemName: "mountain.2.fill")
        Text("roam").font(.system(size: 25, weight: .black, design: .rounded))
        Spacer()
        Text("JAPAN    /    DEMO").font(.caption2.bold()).tracking(1.5)
      }.foregroundStyle(jade)
      HStack(spacing: 5) {
        ForEach(0..<4) { i in Capsule().fill(i <= step ? jade : jade.opacity(0.12)).frame(height: 4)
        }
      }
      Text(titles[step]).font(.system(size: 31, weight: .bold, design: .rounded)).padding(.top, 4)
      Panorama().frame(height: step == 3 ? 200 : 170).clipShape(RoundedRectangle(cornerRadius: 22))
      VStack(alignment: .leading, spacing: 10) {
        if step == 0 {
          row("water.waves", "Lake Kawaguchi", "Fuji Five Lakes", "2 h")
          row("leaf", "Arashiyama", "Kyoto", "3 h")
          row("sailboat", "Kamakura", "Sagami Bay", "1 h")
        } else if step == 1 {
          row("tram.fill", "08:30 Express", "Shinjuku → Kawaguchiko", "10:30")
          row("tram", "10:30 Local", "Shinjuku → Kawaguchiko", "13:05")
          row("tram", "12:30 Express", "Shinjuku → Kawaguchiko", "14:30")
        } else {
          HStack {
            Image(systemName: step == 3 ? "checkmark.circle.fill" : "ticket.fill").font(.title)
              .foregroundStyle(jade)
            Text("Lake Kawaguchi").font(.title3.bold())
            Spacer()
          }
          Divider()
          Text("Shinjuku  →  Kawaguchiko").font(.headline)
          Text("08:30 Express   •   1 traveler").font(.subheadline)
          Text(step == 3 ? "Demo ticket   /   RM 0842" : "Demo booking   /   No payment").font(
            .caption.bold()
          ).foregroundStyle(jade)
        }
      }.id(step)
      Spacer(minLength: 0)
      if step >= 2 {
        Button {
          advance()
        } label: {
          Text(labels[step]).bold().frame(maxWidth: .infinity).padding().background(
            jade, in: Capsule()
          ).foregroundStyle(.white)
        }
      }
    }.padding(22).background(Color(red: 0.98, green: 0.97, blue: 0.93).ignoresSafeArea())
      .foregroundStyle(ink)
  }
  func advance() { withAnimation(.easeInOut(duration: 0.28)) { step = (step + 1) % 4 } }
  func row(_ icon: String, _ title: String, _ subtitle: String, _ time: String) -> some View {
    Button {
      if title == labels[step] { advance() }
    } label: {
      HStack(spacing: 12) {
        Image(systemName: icon).frame(width: 38, height: 38).background(
          jade.opacity(0.10), in: Circle()
        ).foregroundStyle(jade)
        VStack(alignment: .leading, spacing: 4) {
          Text(title).font(.headline)
          Text(subtitle).font(.caption).foregroundStyle(.secondary)
        }
        Spacer()
        Text(time).font(.caption.bold())
        Image(systemName: "chevron.right").font(.caption.bold())
      }.padding(12).background(.white, in: RoundedRectangle(cornerRadius: 16))
    }.buttonStyle(.plain).accessibilityLabel(title)
  }
}

struct WebTrip: UIViewRepresentable {
  func makeUIView(context: Context) -> WKWebView {
    let view = WKWebView()
    #if targetEnvironment(simulator)
    view.isInspectable = true
    let path = extended ? "extended" : ""
    view.load(URLRequest(url: URL(string: "http://127.0.0.1:18764/\(path)")!))
    #else
    guard let page = Bundle.main.url(forResource: "index", withExtension: "html", subdirectory: "site") else {
      preconditionFailure("Missing bundled Roam page")
    }
    let url = extended ? page.appending(queryItems: [URLQueryItem(name: "extended", value: "1")]) : page
    view.loadFileURL(url, allowingReadAccessTo: page.deletingLastPathComponent())
    #endif
    return view
  }
  func updateUIView(_ view: WKWebView, context: Context) {}
}

private let extended = ProcessInfo.processInfo.arguments.contains("-extended")

private struct NativeTrip: View {
  var body: some View {
    if extended { ExtendedTrip() } else { Trip() }
  }
}

private struct ExtendedTrip: View {
  @State private var step = 0
  @State private var query = ""
  @State private var searched = false
  @State private var destination = ""
  @State private var name = ""
  @State private var email = ""
  @State private var pin = ""
  @State private var error = ""
  @FocusState private var focus: String?
  private let titles = ["Find a day trip", "Choose a train", "Traveler details", "Review trip", "Trip booked!"]
  private var matches: [String] {
    let term = query.trimmingCharacters(in: .whitespacesAndNewlines)
    return ["Lake Kawaguchi", "Hakone", "Nikko"].filter {
      term.isEmpty || $0.localizedCaseInsensitiveContains(term)
    }
  }

  private func search() {
    focus = nil
    searched = true
  }

  private func review() {
    focus = nil
    if name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
      error = "Enter a traveler name."
    } else if email.range(of: #"^[^@\s]+@[^@\s]+\.[^@\s]+$"#, options: .regularExpression) == nil {
      error = "Enter a valid email address."
    } else if pin.range(of: #"^[0-9]{4}$"#, options: .regularExpression) == nil {
      error = "Enter a four-digit demo PIN."
    } else {
      name = ""
      email = ""
      pin = ""
      error = ""
      step = 3
    }
  }

  private func primary(_ title: String, _ action: @escaping () -> Void) -> some View {
    Button(action: action) {
      Text(title).bold().foregroundStyle(.white).frame(maxWidth: .infinity, minHeight: 34)
    }.buttonStyle(.borderedProminent).buttonBorderShape(.capsule)
  }

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 12) {
        HStack {
          Text("▲ roam").font(.title2.weight(.black)).foregroundStyle(jade)
          Spacer()
          Text("JAPAN  /  DEMO").font(.caption.bold())
        }
        ProgressView(value: Double(step + 1), total: 5)
        Text(titles[step]).font(.title.bold()).accessibilityAddTraits(.isHeader)
        if step != 2 && focus == nil {
          Panorama().frame(height: 112).clipShape(RoundedRectangle(cornerRadius: 18))
        }
        switch step {
        case 0:
          TextField("Destination", text: $query).accessibilityLabel("Destination")
            .focused($focus, equals: "Destination").submitLabel(.search).onSubmit(search)
            .onChange(of: query) { searched = false }
          primary("Search", search)
          if searched {
            if matches.isEmpty { Text("No trips found.").bold() }
            ForEach(matches, id: \.self) { place in
              Button(place) {
                destination = place
                query = ""
                searched = false
                step = 1
              }.frame(maxWidth: .infinity, minHeight: 46).background(.white, in: RoundedRectangle(cornerRadius: 14))
            }
          }
        case 1:
          Text(destination)
          primary("08:30 Express") { step = 2 }
        case 2:
          Text("Use fictional details only.").font(.subheadline)
          TextField("Traveler name", text: $name).accessibilityLabel("Traveler name").focused($focus, equals: "Name")
          TextField("Email", text: $email).keyboardType(.emailAddress).accessibilityLabel("Email").focused($focus, equals: "Email")
          SecureField("Demo PIN", text: $pin).keyboardType(.numberPad).accessibilityLabel("Demo PIN").focused($focus, equals: "PIN")
          if !error.isEmpty { Text(error).foregroundStyle(.red).font(.subheadline.bold()) }
          primary("Review", review)
        case 3:
          Text(destination).font(.headline)
          Text("08:30 Express")
          primary("Confirm trip") { step = 4 }
        default:
          Text(destination).font(.headline)
          primary("Start over") { destination = ""; step = 0 }
        }
      }.padding(20).textFieldStyle(.roundedBorder).textInputAutocapitalization(.never)
        .autocorrectionDisabled().tint(jade).foregroundStyle(ink)
    }.background(Color(red: 0.98, green: 0.97, blue: 0.93))
  }
}

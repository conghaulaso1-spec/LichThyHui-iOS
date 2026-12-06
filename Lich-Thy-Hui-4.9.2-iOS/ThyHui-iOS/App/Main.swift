import SwiftUI
import WebKit
import UniformTypeIdentifiers
import AVFoundation

@main struct ThyHuiApp: App {
    var body: some Scene { WindowGroup { BrowserRoot().preferredColorScheme(.dark) } }
}
struct BrowserRoot: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> Home { Home() }
    func updateUIViewController(_ uiViewController: Home, context: Context) {}
}
final class Home: UIViewController, WKScriptMessageHandler, UIDocumentPickerDelegate, WKUIDelegate {
    var web: WKWebView!
    var player: AVAudioPlayer?
    var volume: Float = 0.35
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.13, green: 0.09, blue: 0.20, alpha: 1)
        let config = WKWebViewConfiguration()
        let bridge = """
        (()=>{const send=(name,...args)=>window.webkit.messageHandlers.native.postMessage({name,args});window.Lich={read:()=>localStorage.getItem('iosEvents')||'[]',save:s=>localStorage.setItem('iosEvents',s),lunar:(d,m,y)=>vietLunar(d,m,y),openDTU:()=>send('openDTU'),copyDTU:s=>send('copy',s),weather:(u,i)=>send('weather',u,i),music47:(a,v)=>send('music',a,v),pin:()=>send('widget'),pinQuick:()=>send('widget'),pinModule:()=>send('widget'),widgetSettings:()=>send('widget'),alarm:()=>send('alarm'),shortcut:()=>send('shortcut'),widgetData:()=>{},dtuWidget:()=>{},greetings:()=>{},weatherWidget:()=>{}};})();
        """
        if let url = Bundle.main.url(forResource: "lunar-ios", withExtension: "js", subdirectory: "Web"), let lunar = try? String(contentsOf: url, encoding: .utf8) { config.userContentController.addUserScript(WKUserScript(source: lunar, injectionTime: .atDocumentStart, forMainFrameOnly: true)) }
        config.userContentController.addUserScript(WKUserScript(source: bridge, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        config.userContentController.add(self, name: "native")
        web = WKWebView(frame: .zero, configuration: config); web.uiDelegate = self
        web.isOpaque = false; web.backgroundColor = .clear; web.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(web); let g = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([web.topAnchor.constraint(equalTo:g.topAnchor),web.bottomAnchor.constraint(equalTo:g.bottomAnchor),web.leadingAnchor.constraint(equalTo:g.leadingAnchor),web.trailingAnchor.constraint(equalTo:g.trailingAnchor)])
        if let url = Bundle.main.url(forResource:"index",withExtension:"html",subdirectory:"Web") { web.loadFileURL(url,allowingReadAccessTo:url.deletingLastPathComponent()) }
        NotificationCenter.default.addObserver(self, selector:#selector(pause),name:UIApplication.didEnterBackgroundNotification,object:nil)
    }
    @objc func pause(){ player?.pause() }
    func jsString(_ s:String)->String { String(data:(try? JSONEncoder().encode(s)) ?? Data("\"\"".utf8),encoding:.utf8) ?? "\"\"" }
    func notice(_ text:String) { let a=UIAlertController(title:"Lịch Thy Húi",message:text,preferredStyle:.alert);a.addAction(UIAlertAction(title:"Đóng",style:.default));present(a,animated:true) }
    func userContentController(_ userContentController:WKUserContentController,didReceive message:WKScriptMessage) {
        guard message.frameInfo.isMainFrame, message.frameInfo.request.url?.isFileURL == true, let body=message.body as? [String:Any],let name=body["name"] as? String else{return}
        let a=body["args"] as? [Any] ?? []
        switch name {
        case "openDTU": let site=DTU();site.onResult={ [weak self] s in guard let self=self else{return};self.web.evaluateJavaScript("window.dtuResult49(\(self.jsString(s)))") };present(UINavigationController(rootViewController:site),animated:true)
        case "copy": UIPasteboard.general.string=a.first as? String
        case "weather": guard a.count==2,let s=a[0] as? String,let u=URL(string:s),u.scheme=="https",["api.open-meteo.com","geocoding-api.open-meteo.com"].contains(u.host ?? ""),let id=a[1] as? Int else{return};URLSession.shared.dataTask(with:u){[weak self] data,_,_ in let s=data.flatMap{String(data:$0,encoding:.utf8)} ?? "";DispatchQueue.main.async{guard let self=self else{return};self.web.evaluateJavaScript("window.weatherReply46(\(id),\(self.jsString(s)))")}}.resume()
        case "music": let action=a.first as? String ?? "";if action=="pick" {let p=UIDocumentPickerViewController(forOpeningContentTypes:[.audio],asCopy:true);p.delegate=self;present(p,animated:true)} else if action=="play" {player?.play()} else if action=="stop" {player?.pause()} else if action=="volume",a.count>1 {volume=min(1,max(0,(Float(a[1] as? String ?? "0") ?? 0)/100));player?.volume=volume}
        case "widget": notice("Nhấn giữ màn hình chính iPhone → Sửa → Thêm tiện ích → Lịch Thy Húi. Widget iOS hiện có lịch và bản đồ, không đồng bộ các module riêng.")
        case "alarm": notice("Hãy đặt báo thức trong ứng dụng Đồng hồ của iPhone.")
        case "shortcut": notice("iOS không hỗ trợ đổi tùy ý icon gốc trong ứng dụng.")
        default: break
        }
    }
    func documentPicker(_ controller:UIDocumentPickerViewController,didPickDocumentsAt urls:[URL]) {guard let u=urls.first else{return};do{player=try AVAudioPlayer(contentsOf:u);player?.volume=volume;player?.numberOfLoops = -1;player?.play();web.evaluateJavaScript("window.musicStatus47(\(jsString(u.lastPathComponent)))")}catch{notice("Không đọc được bài nhạc")}}
}
final class DTU: UIViewController, WKNavigationDelegate, WKUIDelegate {
    var onResult:((String)->Void)?; var site:WKWebView!; var scale:CGFloat=1
    override func viewDidLoad(){super.viewDidLoad();title="Tra cứu DTU";site=WKWebView();site.navigationDelegate=self;site.uiDelegate=self;view=site
        navigationItem.leftBarButtonItem=UIBarButtonItem(title:"Đóng",style:.plain,target:self,action:#selector(close))
        navigationItem.rightBarButtonItems=[UIBarButtonItem(title:"Nhập lớp",style:.done,target:self,action:#selector(read)),UIBarButtonItem(title:"+",style:.plain,target:self,action:#selector(plus)),UIBarButtonItem(title:"−",style:.plain,target:self,action:#selector(minus))]
        if let u=URL(string:"https://courses.duytan.edu.vn/Sites/Home_ChuongTrinhDaoTao.aspx?p=home_coursesearch"){site.load(URLRequest(url:u))}
    }
    func allowed(_ u:URL?)->Bool{u?.scheme=="https" && u?.host=="courses.duytan.edu.vn"}
    func webView(_ webView:WKWebView,decidePolicyFor navigationAction:WKNavigationAction,decisionHandler:@escaping(WKNavigationActionPolicy)->Void){decisionHandler(allowed(navigationAction.request.url) ? .allow : .cancel)}
    func webView(_ webView:WKWebView,createWebViewWith configuration:WKWebViewConfiguration,for navigationAction:WKNavigationAction,windowFeatures:WKWindowFeatures)->WKWebView?{if allowed(navigationAction.request.url){webView.load(navigationAction.request)};return nil}
    @objc func close(){dismiss(animated:true)}
    @objc func plus(){scale=min(2.5,scale+0.2);site.pageZoom=scale}
    @objc func minus(){scale=max(0.5,scale-0.2);site.pageZoom=scale}
    @objc func read(){guard allowed(site.url),let u=Bundle.main.url(forResource:"dtu-reader",withExtension:"js",subdirectory:"Web"),let script=try? String(contentsOf:u,encoding:.utf8) else{return};site.evaluateJavaScript(script){[weak self] result,error in guard let self=self else{return};if let s=result as? String,s != "[]",error==nil{self.onResult?(s);self.close()}else{let a=UIAlertController(title:"Chưa có bảng lớp",message:"Mở chi tiết môn học trước khi nhập.",preferredStyle:.alert);a.addAction(UIAlertAction(title:"Đóng",style:.default));self.present(a,animated:true)}}}
}

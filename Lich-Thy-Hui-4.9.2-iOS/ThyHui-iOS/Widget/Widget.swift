import SwiftUI
import WidgetKit
struct DayEntry: TimelineEntry { let date: Date }
struct DayProvider: TimelineProvider {
    func placeholder(in context: Context) -> DayEntry { DayEntry(date: Date()) }
    func getSnapshot(in context: Context, completion: @escaping (DayEntry)->Void) { completion(placeholder(in:context)) }
    func getTimeline(in context: Context, completion: @escaping (Timeline<DayEntry>)->Void) {
        let now=Date(); var cal=Calendar(identifier:.gregorian); cal.timeZone=TimeZone(identifier:"Asia/Ho_Chi_Minh")!; let next=cal.date(byAdding:.day,value:1,to:cal.startOfDay(for:now)) ?? now.addingTimeInterval(3600)
        completion(Timeline(entries:[DayEntry(date:now)],policy:.after(next)))
    }
}
struct DayView: View {
    let entry:DayEntry
    var day:String {let f=DateFormatter();f.timeZone=TimeZone(identifier:"Asia/Ho_Chi_Minh");f.dateFormat="dd";return f.string(from:entry.date)}
    var subtitle:String {let f=DateFormatter();f.locale=Locale(identifier:"vi_VN");f.timeZone=TimeZone(identifier:"Asia/Ho_Chi_Minh");f.dateFormat="EEEE, d/M";return f.string(from:entry.date)}
    var content:some View {VStack(alignment:.leading,spacing:5){HStack{VStack(alignment:.leading){Text(subtitle).font(.caption);Text(day).font(.system(size:48,weight:.bold,design:.rounded));Text("Lịch Thy Húi").font(.caption)};Spacer();Image("vietnam48").resizable().scaledToFit()};Text("Hoàng Sa, Trường Sa là của Việt Nam 🇻🇳").font(.caption2).minimumScaleFactor(0.6)}.foregroundColor(.white).padding(8)}
    var body:some View {if #available(iOSApplicationExtension 17.0,*){content.containerBackground(for:.widget){LinearGradient(colors:[.purple.opacity(0.85),.indigo],startPoint:.topLeading,endPoint:.bottomTrailing)}}else{content.background(LinearGradient(colors:[.purple,.indigo],startPoint:.topLeading,endPoint:.bottomTrailing))}}
}
@main struct LichWidget: Widget {var body:some WidgetConfiguration {StaticConfiguration(kind:"LichThyHui",provider:DayProvider()){DayView(entry:$0)}.configurationDisplayName("Lịch Thy Húi").description("Lịch dương và bản đồ Việt Nam.").supportedFamilies([.systemMedium,.systemLarge])}}

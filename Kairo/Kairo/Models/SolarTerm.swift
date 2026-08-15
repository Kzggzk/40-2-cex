import Foundation

struct SolarTerm: Identifiable, Hashable {
    var id: String { key.rawValue + "-\(year)" }
    var key: Key
    var year: Int
    var date: Date

    var name: String { L10n.isChinese ? key.nameZH : key.nameEN }
    var verse: String { L10n.isChinese ? key.verseZH : key.verseEN }
    var season: Season { key.season }

    enum Season: String {
        case spring, summer, autumn, winter

        var title: String {
            switch self {
            case .spring: L10n.isChinese ? "春" : "Spring"
            case .summer: L10n.isChinese ? "夏" : "Summer"
            case .autumn: L10n.isChinese ? "秋" : "Autumn"
            case .winter: L10n.isChinese ? "冬" : "Winter"
            }
        }
    }

    enum Key: String, CaseIterable, Identifiable {
        case xiaohan, dahan
        case lichun, yushui, jingzhe, chunfen, qingming, guyu
        case lixia, xiaoman, mangzhong, xiazhi, xiaoshu, dashu
        case liqiu, chushu, bailu, qiufen, hanlu, shuangjiang
        case lidong, xiaoxue, daxue, dongzhi

        var id: String { rawValue }

        var nameZH: String {
            switch self {
            case .lichun: "立春"
            case .yushui: "雨水"
            case .jingzhe: "惊蛰"
            case .chunfen: "春分"
            case .qingming: "清明"
            case .guyu: "谷雨"
            case .lixia: "立夏"
            case .xiaoman: "小满"
            case .mangzhong: "芒种"
            case .xiazhi: "夏至"
            case .xiaoshu: "小暑"
            case .dashu: "大暑"
            case .liqiu: "立秋"
            case .chushu: "处暑"
            case .bailu: "白露"
            case .qiufen: "秋分"
            case .hanlu: "寒露"
            case .shuangjiang: "霜降"
            case .lidong: "立冬"
            case .xiaoxue: "小雪"
            case .daxue: "大雪"
            case .dongzhi: "冬至"
            case .xiaohan: "小寒"
            case .dahan: "大寒"
            }
        }

        var nameEN: String {
            switch self {
            case .lichun: "Start of Spring"
            case .yushui: "Rain Water"
            case .jingzhe: "Awakening Insects"
            case .chunfen: "Spring Equinox"
            case .qingming: "Clear Bright"
            case .guyu: "Grain Rain"
            case .lixia: "Start of Summer"
            case .xiaoman: "Grain Buds"
            case .mangzhong: "Grain in Ear"
            case .xiazhi: "Summer Solstice"
            case .xiaoshu: "Minor Heat"
            case .dashu: "Major Heat"
            case .liqiu: "Start of Autumn"
            case .chushu: "End of Heat"
            case .bailu: "White Dew"
            case .qiufen: "Autumn Equinox"
            case .hanlu: "Cold Dew"
            case .shuangjiang: "Frost Descent"
            case .lidong: "Start of Winter"
            case .xiaoxue: "Minor Snow"
            case .daxue: "Major Snow"
            case .dongzhi: "Winter Solstice"
            case .xiaohan: "Minor Cold"
            case .dahan: "Major Cold"
            }
        }

        var verseZH: String {
            switch self {
            case .lichun: "风把土叫醒了"
            case .yushui: "雨开始认得路"
            case .jingzhe: "雷是春天的敲门"
            case .chunfen: "昼夜平分这一口呼吸"
            case .qingming: "把思念洗得发亮"
            case .guyu: "种子听见自己的名字"
            case .lixia: "光开始有重量"
            case .xiaoman: "河面刚刚满过脚踝"
            case .mangzhong: "麦芒刺痛了风"
            case .xiazhi: "白昼把夜叠得很薄"
            case .xiaoshu: "蝉把热写在树上"
            case .dashu: "连影子都出汗"
            case .liqiu: "第一片叶子决定离开"
            case .chushu: "热退到石头缝里"
            case .bailu: "草尖托着一颗黎明"
            case .qiufen: "秤杆停在天地中间"
            case .hanlu: "露水学会了冷"
            case .shuangjiang: "世界被轻轻镀银"
            case .lidong: "门缝里开始藏风"
            case .xiaoxue: "雪还不会大声说话"
            case .daxue: "路被安静盖住"
            case .dongzhi: "最长的夜里点一盏很小的灯"
            case .xiaohan: "骨头里的冬天到了"
            case .dahan: "冷把一年收成一句"
            }
        }

        var verseEN: String {
            switch self {
            case .lichun: "The wind wakes the soil."
            case .yushui: "Rain remembers the way home."
            case .jingzhe: "Thunder knocks for spring."
            case .chunfen: "Day and night share one breath."
            case .qingming: "Grief washed until it shines."
            case .guyu: "Seeds hear their own names."
            case .lixia: "Light begins to have weight."
            case .xiaoman: "The river just covers the ankle."
            case .mangzhong: "Awns of wheat sting the wind."
            case .xiazhi: "Daylight folds the night thin."
            case .xiaoshu: "Cicadas write heat into the trees."
            case .dashu: "Even shadows perspire."
            case .liqiu: "The first leaf decides to leave."
            case .chushu: "Heat retreats into stone."
            case .bailu: "Grass holds a bead of dawn."
            case .qiufen: "The scale rests between heaven and earth."
            case .hanlu: "Dew learns how to be cold."
            case .shuangjiang: "The world is lightly silvered."
            case .lidong: "Wind hides in the door crack."
            case .xiaoxue: "Snow still speaks in a whisper."
            case .daxue: "The road is covered by quiet."
            case .dongzhi: "In the longest night, a very small lamp."
            case .xiaohan: "Winter arrives in the bones."
            case .dahan: "Cold gathers the year into one sentence."
            }
        }

        var season: Season {
            switch self {
            case .lichun, .yushui, .jingzhe, .chunfen, .qingming, .guyu: .spring
            case .lixia, .xiaoman, .mangzhong, .xiazhi, .xiaoshu, .dashu: .summer
            case .liqiu, .chushu, .bailu, .qiufen, .hanlu, .shuangjiang: .autumn
            case .lidong, .xiaoxue, .daxue, .dongzhi, .xiaohan, .dahan: .winter
            }
        }

        /// Civil month-day used when a year has no exact override.
        var typical: (month: Int, day: Int) {
            switch self {
            case .xiaohan: (1, 6)
            case .dahan: (1, 20)
            case .lichun: (2, 4)
            case .yushui: (2, 19)
            case .jingzhe: (3, 6)
            case .chunfen: (3, 21)
            case .qingming: (4, 5)
            case .guyu: (4, 20)
            case .lixia: (5, 6)
            case .xiaoman: (5, 21)
            case .mangzhong: (6, 6)
            case .xiazhi: (6, 21)
            case .xiaoshu: (7, 7)
            case .dashu: (7, 23)
            case .liqiu: (8, 8)
            case .chushu: (8, 23)
            case .bailu: (9, 8)
            case .qiufen: (9, 23)
            case .hanlu: (10, 8)
            case .shuangjiang: (10, 23)
            case .lidong: (11, 7)
            case .xiaoxue: (11, 22)
            case .daxue: (12, 7)
            case .dongzhi: (12, 22)
            }
        }
    }

    /// Published civil dates for nearby years (Asia/Shanghai convention).
    private static let overrides: [Int: [Key: (Int, Int)]] = [
        2025: [
            .xiaohan: (1, 5), .dahan: (1, 20),
            .lichun: (2, 3), .yushui: (2, 18), .jingzhe: (3, 5), .chunfen: (3, 20),
            .qingming: (4, 4), .guyu: (4, 20),
            .lixia: (5, 5), .xiaoman: (5, 21), .mangzhong: (6, 5), .xiazhi: (6, 21),
            .xiaoshu: (7, 7), .dashu: (7, 22),
            .liqiu: (8, 7), .chushu: (8, 23), .bailu: (9, 7), .qiufen: (9, 23),
            .hanlu: (10, 8), .shuangjiang: (10, 23),
            .lidong: (11, 7), .xiaoxue: (11, 22), .daxue: (12, 7), .dongzhi: (12, 21)
        ],
        2026: [
            .xiaohan: (1, 5), .dahan: (1, 20),
            .lichun: (2, 4), .yushui: (2, 18), .jingzhe: (3, 5), .chunfen: (3, 20),
            .qingming: (4, 5), .guyu: (4, 20),
            .lixia: (5, 6), .xiaoman: (5, 21), .mangzhong: (6, 6), .xiazhi: (6, 21),
            .xiaoshu: (7, 7), .dashu: (7, 23),
            .liqiu: (8, 7), .chushu: (8, 23), .bailu: (9, 7), .qiufen: (9, 23),
            .hanlu: (10, 8), .shuangjiang: (10, 23),
            .lidong: (11, 7), .xiaoxue: (11, 22), .daxue: (12, 7), .dongzhi: (12, 22)
        ],
        2027: [
            .xiaohan: (1, 5), .dahan: (1, 20),
            .lichun: (2, 4), .yushui: (2, 18), .jingzhe: (3, 6), .chunfen: (3, 21),
            .qingming: (4, 5), .guyu: (4, 20),
            .lixia: (5, 6), .xiaoman: (5, 21), .mangzhong: (6, 6), .xiazhi: (6, 21),
            .xiaoshu: (7, 7), .dashu: (7, 23),
            .liqiu: (8, 8), .chushu: (8, 23), .bailu: (9, 8), .qiufen: (9, 23),
            .hanlu: (10, 8), .shuangjiang: (10, 24),
            .lidong: (11, 7), .xiaoxue: (11, 22), .daxue: (12, 7), .dongzhi: (12, 22)
        ]
    ]

    static func all(in year: Int, calendar: Calendar = .current) -> [SolarTerm] {
        Key.allCases.compactMap { key in
            let pair = overrides[year]?[key] ?? (key.typical.month, key.typical.day)
            guard let date = calendar.date(from: DateComponents(year: year, month: pair.0, day: pair.1)) else {
                return nil
            }
            return SolarTerm(key: key, year: year, date: date)
        }
        .sorted { $0.date < $1.date }
    }

    static func current(on day: Date = .now, calendar: Calendar = .current) -> SolarTerm? {
        let year = calendar.component(.year, from: day)
        let terms = all(in: year - 1, calendar: calendar) + all(in: year, calendar: calendar)
        return terms.last { $0.date.startOfDay <= day.startOfDay }
    }

    static func term(on day: Date, calendar: Calendar = .current) -> SolarTerm? {
        let year = calendar.component(.year, from: day)
        return all(in: year, calendar: calendar).first { calendar.isDate($0.date, inSameDayAs: day) }
    }
}

struct DoubleHour: Identifiable, Hashable {
    var id: String { key }
    var key: String
    var nameZH: String
    var nameEN: String
    var startHour: Int

    var name: String { L10n.isChinese ? nameZH : nameEN }

    static let all: [DoubleHour] = [
        .init(key: "zi", nameZH: "子", nameEN: "Zi", startHour: 23),
        .init(key: "chou", nameZH: "丑", nameEN: "Chou", startHour: 1),
        .init(key: "yin", nameZH: "寅", nameEN: "Yin", startHour: 3),
        .init(key: "mao", nameZH: "卯", nameEN: "Mao", startHour: 5),
        .init(key: "chen", nameZH: "辰", nameEN: "Chen", startHour: 7),
        .init(key: "si", nameZH: "巳", nameEN: "Si", startHour: 9),
        .init(key: "wu", nameZH: "午", nameEN: "Wu", startHour: 11),
        .init(key: "wei", nameZH: "未", nameEN: "Wei", startHour: 13),
        .init(key: "shen", nameZH: "申", nameEN: "Shen", startHour: 15),
        .init(key: "you", nameZH: "酉", nameEN: "You", startHour: 17),
        .init(key: "xu", nameZH: "戌", nameEN: "Xu", startHour: 19),
        .init(key: "hai", nameZH: "亥", nameEN: "Hai", startHour: 21)
    ]

    static func current(at date: Date = .now, calendar: Calendar = .current) -> DoubleHour {
        at(hour: calendar.component(.hour, from: date))
    }

    static func at(hour: Int) -> DoubleHour {
        let normalized = ((hour % 24) + 24) % 24
        if normalized >= 23 || normalized < 1 { return all[0] }
        return all.first { normalized >= $0.startHour && normalized < $0.startHour + 2 } ?? all[0]
    }
}

enum NowVerse {
    static func line(at date: Date = .now) -> String {
        let term = SolarTerm.current(on: date)
        let hour = DoubleHour.current(at: date)
        if let term {
            return "\(term.name) · \(hour.name)  \(term.verse)"
        }
        return hour.name
    }
}

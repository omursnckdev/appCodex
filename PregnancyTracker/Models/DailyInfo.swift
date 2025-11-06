import Foundation

struct DailyInfo: Identifiable, Codable {
    var id: String { "\(week)-\(day)" }
    var week: Int
    var day: Int
    var title: String
    var babyDevelopment: String
    var motherChanges: String
    var tips: [String]
    var cautions: [String]
    var beneficialActivities: [String]
    var avoidActivities: [String]

    // Size comparison for baby
    var babySize: BabySize

    struct BabySize: Codable {
        var comparison: String // e.g., "Blueberry", "Lime", "Avocado"
        var lengthCM: Double
        var weightGrams: Double
    }
}

// Sample data provider
class DailyInfoProvider {
    static func getInfo(for week: Int, day: Int) -> DailyInfo {
        // This is sample data - in a real app, this would come from a database or API
        let weeklyInfo = weeklyData[week] ?? defaultWeeklyInfo(for: week)
        return DailyInfo(
            week: week,
            day: day,
            title: weeklyInfo.title,
            babyDevelopment: weeklyInfo.babyDevelopment,
            motherChanges: weeklyInfo.motherChanges,
            tips: weeklyInfo.tips,
            cautions: weeklyInfo.cautions,
            beneficialActivities: weeklyInfo.beneficialActivities,
            avoidActivities: weeklyInfo.avoidActivities,
            babySize: weeklyInfo.babySize
        )
    }

    private static func defaultWeeklyInfo(for week: Int) -> DailyInfo {
        return DailyInfo(
            week: week,
            day: 1,
            title: "Week \(week)",
            babyDevelopment: "Your baby is growing!",
            motherChanges: "You may experience various changes.",
            tips: ["Stay hydrated", "Rest when needed", "Eat nutritious foods"],
            cautions: ["Avoid heavy lifting", "No alcohol or smoking"],
            beneficialActivities: ["Light walking", "Prenatal yoga", "Swimming"],
            avoidActivities: ["Contact sports", "Hot tubs", "Unpasteurized foods"],
            babySize: DailyInfo.BabySize(comparison: "Growing", lengthCM: Double(week), weightGrams: Double(week * 10))
        )
    }

    // Sample weekly data (you'll expand this with real pregnancy data)
    private static let weeklyData: [Int: DailyInfo] = [
        4: DailyInfo(
            week: 4,
            day: 1,
            title: "Tiny Poppy Seed",
            babyDevelopment: "Your baby is the size of a poppy seed. The neural tube, which will become the brain and spinal cord, is forming.",
            motherChanges: "You might not notice any changes yet, but implantation may cause light spotting.",
            tips: ["Start taking prenatal vitamins with folic acid", "Schedule your first prenatal appointment"],
            cautions: ["Avoid alcohol and smoking", "Be cautious with medications - consult your doctor"],
            beneficialActivities: ["Gentle exercise", "Healthy eating", "Adequate sleep"],
            avoidActivities: ["Alcohol", "Smoking", "Raw fish and unpasteurized dairy"],
            babySize: DailyInfo.BabySize(comparison: "Poppy seed", lengthCM: 0.2, weightGrams: 0.1)
        ),
        8: DailyInfo(
            week: 8,
            day: 1,
            title: "Little Raspberry",
            babyDevelopment: "Baby is about the size of a raspberry. Tiny fingers and toes are forming, and the heart is beating rapidly.",
            motherChanges: "Morning sickness may be at its peak. Your uterus is expanding, and you may feel more tired than usual.",
            tips: ["Eat small, frequent meals", "Stay hydrated", "Get plenty of rest"],
            cautions: ["Avoid heavy lifting", "Stay away from cat litter (toxoplasmosis risk)"],
            beneficialActivities: ["Prenatal yoga", "Walking", "Swimming"],
            avoidActivities: ["Contact sports", "Hot yoga", "Saunas and hot tubs"],
            babySize: DailyInfo.BabySize(comparison: "Raspberry", lengthCM: 1.6, weightGrams: 1.0)
        ),
        12: DailyInfo(
            week: 12,
            day: 1,
            title: "Sweet Lime",
            babyDevelopment: "Your baby is the size of a lime! Reflexes are developing, and the baby can open and close fingers.",
            motherChanges: "Morning sickness may start to ease. Your baby bump might start showing.",
            tips: ["Continue prenatal vitamins", "Consider maternity clothes", "Stay active with gentle exercise"],
            cautions: ["Avoid raw or undercooked meats", "Be careful with caffeine intake"],
            beneficialActivities: ["Prenatal swimming", "Meditation", "Kegel exercises"],
            avoidActivities: ["Contact sports", "Activities with fall risk", "X-rays"],
            babySize: DailyInfo.BabySize(comparison: "Lime", lengthCM: 5.4, weightGrams: 14.0)
        ),
        20: DailyInfo(
            week: 20,
            day: 1,
            title: "Beautiful Banana",
            babyDevelopment: "Halfway there! Baby is the size of a banana and can hear sounds. You might feel kicks!",
            motherChanges: "Your baby bump is definitely showing now. You may experience back pain and round ligament pain.",
            tips: ["Sleep on your left side", "Use a pregnancy pillow", "Stay active"],
            cautions: ["Watch your posture", "Avoid lying flat on your back for long periods"],
            beneficialActivities: ["Swimming", "Prenatal massage", "Pelvic floor exercises"],
            avoidActivities: ["Heavy lifting", "High-impact exercises", "Sleeping on your back"],
            babySize: DailyInfo.BabySize(comparison: "Banana", lengthCM: 16.4, weightGrams: 300.0)
        ),
        30: DailyInfo(
            week: 30,
            day: 1,
            title: "Lovely Cabbage",
            babyDevelopment: "Baby is the size of a cabbage and gaining weight rapidly. Eyes can open and close, and baby can distinguish light from dark.",
            motherChanges: "You may feel shortness of breath as baby grows. Braxton Hicks contractions may occur.",
            tips: ["Practice breathing exercises", "Prepare nursery", "Start childbirth classes"],
            cautions: ["Monitor for signs of preterm labor", "Watch for excessive swelling"],
            beneficialActivities: ["Gentle stretching", "Walking", "Birth preparation classes"],
            avoidActivities: ["Strenuous exercise", "Lying flat", "Long periods of standing"],
            babySize: DailyInfo.BabySize(comparison: "Cabbage", lengthCM: 39.9, weightGrams: 1319.0)
        ),
        40: DailyInfo(
            week: 40,
            day: 1,
            title: "Ready to Meet You!",
            babyDevelopment: "Baby is full term and ready to be born! Average size is like a small watermelon.",
            motherChanges: "You're likely feeling very ready to meet your baby. Contractions may start any time.",
            tips: ["Have your hospital bag ready", "Rest as much as possible", "Stay close to home"],
            cautions: ["Know the signs of labor", "Call your doctor if water breaks or contractions are regular"],
            beneficialActivities: ["Walking to help labor progress", "Relaxation techniques", "Light stretching"],
            avoidActivities: ["Traveling far from home", "Strenuous activities"],
            babySize: DailyInfo.BabySize(comparison: "Small watermelon", lengthCM: 51.2, weightGrams: 3400.0)
        )
    ]
}

struct PressArticle {
    let title: String
    let outlet: String
    let date: String
    let url: String

    static let xarraGaadyInterview = PressArticle(
        title: "De Xàbia a San Francisco: el premio que impulsa a Dani Devesa a seguir eliminando barreras tecnológicas",
        outlet: "Jávea.com",
        date: "19 December 2026",
        url: "https://www.javea.com/de-xabia-a-san-francisco-el-premio-que-impulsa-a-dani-devesa-a-seguir-eliminando-barreras-tecnologicas/"
    )

    static let coverage = [
        xarraGaadyInterview,
        PressArticle(
            title: "Dani Devesa, el talento de Xàbia que ha llevado ‘Xarra’ hasta los premios Gaadys",
            outlet: "Jávea.com",
            date: "1 October 2026",
            url: "https://www.javea.com/dani-devesa-el-talento-de-xabia-que-ha-llevado-xarra-hasta-los-premios-gaadys/"
        ),
        PressArticle(
            title: "Xarra, la app del ingeniero de Xàbia Dani Devesa galardonada en los Premios Gaady 2026",
            outlet: "Xàbia al Día",
            date: "29 September 2026",
            url: "https://xabiaaldia.com/art/159995/xarra-app-dani-devesa-xabia-premios-gaady"
        )
    ]
}

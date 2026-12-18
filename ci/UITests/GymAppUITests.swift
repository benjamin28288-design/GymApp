import XCTest

// Pruebas de interfaz que recorren la app como lo haría el profesor.
// Las capturas se guardan en /tmp/gymapp-shots (Mac del CI) y como adjuntos del xcresult.
final class GymAppUITests: XCTestCase {
    private let shotsDir = URL(fileURLWithPath: "/tmp/gymapp-shots")

    override func setUp() {
        continueAfterFailure = false
    }

    private func shot(_ name: String) {
        let screenshot = XCUIScreen.main.screenshot()
        try? FileManager.default.createDirectory(at: shotsDir, withIntermediateDirectories: true)
        try? screenshot.pngRepresentation.write(to: shotsDir.appendingPathComponent("\(name).png"))
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    private func button(_ app: XCUIApplication, containing text: String) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label CONTAINS %@", text)).firstMatch
    }

    private func wait(_ seconds: TimeInterval) {
        Thread.sleep(forTimeInterval: seconds)
    }

    // 1) El workflow bloquea wger.de: estado de error, Mi rutina vacía y Reintentar.
    func test1_ErrorRetryAndEmptyRoutine() {
        let app = XCUIApplication()
        app.launch()

        let retry = app.buttons["Reintentar"]
        XCTAssertTrue(retry.waitForExistence(timeout: 60), "No apareció el botón Reintentar")
        XCTAssertTrue(app.staticTexts["No se pudo cargar"].exists)
        XCTAssertTrue(app.staticTexts["No hay conexión a internet."].exists)
        shot("E1_error_reintentar")

        app.tabBars.buttons["Mi rutina"].tap()
        _ = app.staticTexts["Tu rutina está vacía"].waitForExistence(timeout: 15)
        wait(2)
        shot("E2_mi_rutina_vacia")
        app.tabBars.buttons["Ejercicios"].tap()

        // Espera a que el workflow desbloquee wger.de y prueba «Reintentar».
        let deadline = Date().addingTimeInterval(150)
        while !FileManager.default.fileExists(atPath: "/tmp/gymapp-unblocked") && Date() < deadline {
            wait(1)
        }
        wait(5)
        retry.tap()
        XCTAssertTrue(app.scrollViews.buttons.firstMatch.waitForExistence(timeout: 60), "Reintentar no cargó los datos")
        wait(3)
        shot("E3_reintentar_carga_datos")
    }

    // 2) Grid, Picker, detalle, guardar en Firestore y Mi rutina en tiempo real.
    func test2_DetailSaveAndRealtimeRoutine() {
        let app = XCUIApplication()
        app.launch()
        shot("M0_cargando_ejercicios")

        let first = app.scrollViews.buttons.firstMatch
        XCTAssertTrue(first.waitForExistence(timeout: 60), "No cargó el grid de ejercicios")
        wait(5)
        shot("M1_grid_pecho")

        // Bonus: cambiar de categoría y recargar.
        button(app, containing: "Categoría").tap()
        app.buttons["Piernas"].tap()
        wait(2)
        XCTAssertTrue(app.scrollViews.buttons.firstMatch.waitForExistence(timeout: 60))
        wait(4)
        shot("M2_grid_piernas")
        button(app, containing: "Categoría").tap()
        app.buttons["Pecho"].tap()
        wait(2)
        XCTAssertTrue(app.scrollViews.buttons.firstMatch.waitForExistence(timeout: 60))
        wait(3)

        // Detalle
        app.scrollViews.buttons.firstMatch.tap()
        let add = button(app, containing: "Agregar a mi rutina")
        let saved = button(app, containing: "En mi rutina")
        XCTAssertTrue(add.waitForExistence(timeout: 15) || saved.exists, "No se abrió el detalle")
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Músculos:'")).firstMatch.exists)
        wait(3)
        shot("M3_detalle")

        // Guardar
        if add.exists { add.tap() }
        XCTAssertTrue(saved.waitForExistence(timeout: 15), "El botón no cambió a «En mi rutina»")
        XCTAssertFalse(saved.isEnabled, "El botón debería quedar desactivado")
        wait(2)
        shot("M4_detalle_en_mi_rutina")

        // Mi rutina se actualiza sola
        app.tabBars.buttons["Mi rutina"].tap()
        XCTAssertTrue(app.collectionViews.cells.firstMatch.waitForExistence(timeout: 15), "Mi rutina no muestra el elemento")
        wait(3)
        shot("M5_mi_rutina_tiempo_real")
    }

    // 3) Al reabrir la app, el ejercicio sigue marcado: no se puede guardar dos veces.
    func test3_NoDuplicatesAfterRelaunch() {
        let app = XCUIApplication()
        app.launch()
        let first = app.scrollViews.buttons.firstMatch
        XCTAssertTrue(first.waitForExistence(timeout: 60))
        wait(3)
        first.tap()
        let saved = button(app, containing: "En mi rutina")
        XCTAssertTrue(saved.waitForExistence(timeout: 15), "Tras reabrir, el ejercicio debería seguir «En mi rutina»")
        XCTAssertFalse(button(app, containing: "Agregar a mi rutina").exists)
        wait(2)
        shot("M6_sin_duplicados_tras_reabrir")
    }
}

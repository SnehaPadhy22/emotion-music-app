allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

/* ---------- BUILD FOLDER CLEAN FIX ---------- */

val newBuildDir: Directory =
    rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

/* ---------- SUBPROJECT BUILD DIR FIX ---------- */

subprojects {
    val newSubBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubBuildDir)
}

/* ---------- This is REQUIRED for Flutter app module ---------- */

subprojects {
    project.evaluationDependsOn(":app")
}

/* ---------- CLEAN TASK ---------- */

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}

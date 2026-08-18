allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

subprojects {
    project.evaluationDependsOn(":app")
}

subprojects {
    val configureInAppWebView = {
        if (name == "flutter_inappwebview_android") {
            val androidExt = extensions.findByName("android")
            if (androidExt != null) {
                val base = androidExt as com.android.build.gradle.BaseExtension
                val proguardFile = base.getDefaultProguardFile("proguard-android-optimize.txt")
                base.buildTypes.all {
                    setProguardFiles(listOf(proguardFile, "proguard-rules.pro"))
                }
            }
        }
    }
    if (state.executed) {
        configureInAppWebView()
    } else {
        afterEvaluate { configureInAppWebView() }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}

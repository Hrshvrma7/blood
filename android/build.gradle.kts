buildscript {
    repositories {
        google()
        mavenCentral()
    }
    dependencies {
        classpath("com.android.tools.build:gradle:8.1.0")
        classpath("com.google.gms:google-services:4.4.1") // Required for Firebase
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}



tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
apply(plugin = "com.google.gms.google-services")

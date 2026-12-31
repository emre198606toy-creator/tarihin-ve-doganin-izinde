using System;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEditor.Build.Reporting;
using UnityEngine;
using UnityEngine.SceneManagement;

public static class AndroidBuild
{
    public static void PerformBuild()
    {
        const string scenePath = "Assets/Scenes/AndroidBuildScene.unity";
        if (!AssetDatabase.IsValidFolder("Assets/Scenes"))
            AssetDatabase.CreateFolder("Assets", "Scenes");

        // Recreate a clean scene so malformed or duplicated legacy scene YAML
        // cannot block the automated Android build. WorldBootstrap builds the
        // playable prototype at runtime.
        Scene scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);
        if (!EditorSceneManager.SaveScene(scene, scenePath))
            throw new Exception("Could not save generated Android build scene.");

        EditorBuildSettings.scenes = new[]
        {
            new EditorBuildSettingsScene(scenePath, true)
        };

        EditorUserBuildSettings.SwitchActiveBuildTarget(BuildTargetGroup.Android, BuildTarget.Android);
        PlayerSettings.companyName = "Tarihin ve Doganin Izinde";
        PlayerSettings.productName = "Tarihin ve Doganin Izinde";
        PlayerSettings.SetApplicationIdentifier(BuildTargetGroup.Android, "com.emretoy.tarihindoganinizinde");

        var options = new BuildPlayerOptions
        {
            scenes = new[] { scenePath },
            locationPathName = "build/TarihinVeDoganinIzinde.apk",
            target = BuildTarget.Android,
            options = BuildOptions.None
        };

        BuildReport report = BuildPipeline.BuildPlayer(options);
        if (report.summary.result != BuildResult.Succeeded)
            throw new Exception("Android build failed: " + report.summary.result + " / " + report.summary.totalErrors + " errors.");

        Debug.Log("Android APK created: " + options.locationPathName);
    }
}
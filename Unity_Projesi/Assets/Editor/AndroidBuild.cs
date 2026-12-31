using System;
using System.Linq;
using UnityEditor;
using UnityEditor.Build.Reporting;
using UnityEngine;

public static class AndroidBuild
{
    public static void PerformBuild()
    {
        var scenes = AssetDatabase.FindAssets("t:Scene", new[] { "Assets/Scenes" })
            .Select(AssetDatabase.GUIDToAssetPath)
            .Where(path => !string.IsNullOrEmpty(path))
            .OrderBy(path => path)
            .ToArray();

        if (scenes.Length == 0)
            throw new Exception("No Unity scenes found under Assets/Scenes.");

        EditorUserBuildSettings.SwitchActiveBuildTarget(BuildTargetGroup.Android, BuildTarget.Android);
        PlayerSettings.companyName = "Tarihin ve Doganin Izinde";
        PlayerSettings.productName = "Tarihin ve Doganin Izinde";
        PlayerSettings.SetApplicationIdentifier(BuildTargetGroup.Android, "com.emretoy.tarihindoganinizinde");

        var options = new BuildPlayerOptions
        {
            scenes = scenes,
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
using System;
using System.IO;
using UnityEngine;
[Serializable]
public class WorldSaveData
{
    public string playerName = "Gezgin";
    public string selectedRegion = "Ankara";
    public int discoveredPlaces = 0;
    public float playerX, playerY, playerZ;
    public string lastSavedUtc;
}
public class LocalSaveSystem : MonoBehaviour
{
    private string SavePath => Path.Combine(Application.persistentDataPath, "world-save.json");
    public void Save(Transform player)
    {
        var data = new WorldSaveData();
        if (player != null) { data.playerX = player.position.x; data.playerY = player.position.y; data.playerZ = player.position.z; }
        data.lastSavedUtc = DateTime.UtcNow.ToString("o");
        File.WriteAllText(SavePath, JsonUtility.ToJson(data, true));
        Debug.Log("Local progress saved: " + SavePath);
    }
    public WorldSaveData Load()
    {
        if (!File.Exists(SavePath)) return new WorldSaveData();
        try { return JsonUtility.FromJson<WorldSaveData>(File.ReadAllText(SavePath)); }
        catch (Exception ex) { Debug.LogWarning("Save could not be read: " + ex.Message); return new WorldSaveData(); }
    }
}
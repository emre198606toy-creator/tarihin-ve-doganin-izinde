using UnityEngine;
public interface IWorldDataRepository { WorldSaveData LoadProgress(); void SaveProgress(Transform player); }
public class LocalWorldDataRepository:MonoBehaviour,IWorldDataRepository { LocalSaveSystem local; void Awake(){local=GetComponent<LocalSaveSystem>();} public WorldSaveData LoadProgress(){return local!=null?local.Load():new WorldSaveData();} public void SaveProgress(Transform player){if(local!=null)local.Save(player);} }

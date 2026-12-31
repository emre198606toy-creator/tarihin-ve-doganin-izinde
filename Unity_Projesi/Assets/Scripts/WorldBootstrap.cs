using UnityEngine;
public class WorldBootstrap : MonoBehaviour {
 [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.AfterSceneLoad)]
 static void Boot(){if(Object.FindObjectOfType<WorldBootstrap>()==null)new GameObject("StarterWorld").AddComponent<WorldBootstrap>();}
 void Start(){
  RenderSettings.ambientLight=new Color(.62f,.68f,.76f);RenderSettings.fog=true;RenderSettings.fogColor=new Color(.66f,.75f,.84f);RenderSettings.fogDensity=.006f;
  Make(PrimitiveType.Plane,"Ground",Vector3.zero,new Vector3(8,1,8),new Color(.28f,.48f,.26f));
  Make(PrimitiveType.Cube,"Building_A",new Vector3(7,2,5),new Vector3(4,4,4),new Color(.72f,.65f,.54f));
  Make(PrimitiveType.Cube,"Building_B",new Vector3(-7,2.5f,7),new Vector3(5,5,4),new Color(.58f,.66f,.74f));
  var p=new GameObject("Explorer");p.transform.position=new Vector3(0,1.1f,0);var cc=p.AddComponent<CharacterController>();cc.height=1.8f;cc.radius=.35f;var movement=p.AddComponent<ExplorerMovement>();
  var co=new GameObject("FollowCamera");var cam=co.AddComponent<Camera>();cam.tag="MainCamera";cam.fieldOfView=65;var follow=co.AddComponent<CameraFollow>();follow.target=p.transform;co.transform.position=p.transform.position+new Vector3(0,4,-6);
  var vehicle=gameObject.AddComponent<VehiclePrototype>();vehicle.player=p.transform;vehicle.cameraFollow=follow;
  var mobile=gameObject.AddComponent<MobileControls>();mobile.explorer=movement;mobile.cameraFollow=follow;mobile.vehicle=vehicle;
  var save=gameObject.AddComponent<LocalSaveSystem>();save.Save(p.transform);
  var sun=new GameObject("SunLight").AddComponent<Light>();sun.type=LightType.Directional;sun.transform.rotation=Quaternion.Euler(50,-30,0);sun.gameObject.AddComponent<DayNightCycle>();
  new GameObject("WeatherController").AddComponent<WeatherPrototype>();
 }
 GameObject Make(PrimitiveType t,string n,Vector3 pos,Vector3 scale,Color c){var o=GameObject.CreatePrimitive(t);o.name=n;o.transform.position=pos;o.transform.localScale=scale;o.GetComponent<Renderer>().material.color=c;return o;}
}
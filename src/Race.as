#if TURBO
// Native numbered grid -> track list -> fresh, catalog-verified map.
// Neither mouse coordinates nor a time limit arm a campaign route.
bool excluded=false;
int route=0;
uint routeAt=0;
bool fresh=false, locked=false, loading=false;
string temporary="", collection="", tripMap="";
// Captured at the last verified point before the write. Never restored from settings.
string priorSkin="";
vec3 priorPaint;
uint since=0, attempts=0;

void ForgetRoute(){route=0;fresh=false;tripMap="";}
bool MenuReady(){
    auto a=cast<CTrackMania>(GetApp());
    return a !is null && a.ManiaPlanetScriptAPI !is null &&
        int(a.ManiaPlanetScriptAPI.ActiveContext)==16 && a.EditorBase is null &&
        a.CurrentPlayground is null && a.Challenge is null &&
        a.ManiaPlanetScriptAPI.CurrentMap is null && a.MenuManager !is null &&
        a.MenuManager.MenuCustom_CurrentManiaApp !is null;
}
int PageKind(){
    auto m=cast<CTrackMania>(GetApp()).MenuManager.MenuCustom_CurrentManiaApp;
    if(m.UILayers.Length>80)return 0;
    int mask=0;
    for(uint i=0;i<m.UILayers.Length;i++){
        auto l=m.UILayers[i];
        if(l is null || !l.IsVisible || l.LocalPage is null)continue;
        if(i>30)return 0;
        mask|=1<<int(i);
    }
    // Shared layers 0,1,2,3,6,7,14.
    int baseMask=16591;
    if(mask==(baseMask | (1<<8) | (1<<10) | (1<<30)))return 1;
    if(mask==(baseMask | (1<<12) | (1<<17)))return 2;
    if(mask==(baseMask | (1<<11) | (1<<17)))return 3;
    if(mask==(baseMask | (1<<11) | (1<<12) | (1<<17)))return 4;
    return 0;
}
// An explicit click on Double Driver or Record Center is a veto only.
// Ordinary Select, keyboard confirmation and direct row clicks are equivalent.
void ObserveSolo(int x,int y){
    if(temporary!="" || !MenuReady() || !StandardView() || PageKind()!=1)return;
    int px=x*1600/Display::GetWidth(), py=y*900/Display::GetHeight();
    if(px>=920 && px<1424 && py>=504 && py<532){excluded=false;return;}
    if((px>=920 && px<1424 && py>=532 && py<562) ||
       (px>=535 && px<1060 && py>=493 && py<532))excluded=true;
}
// The selected map must match the numbered map in a complete, unambiguous
// native campaign catalog. Never infer the car from a track number.
bool OnBoard(CGameCtnChallengeInfo@ target){
    auto menu=cast<CTrackMania>(GetApp()).MenuManager.MenuCustom_CurrentManiaApp;
    if(menu.DataMgr is null || target.MapUid=="")return false;
    auto maps=menu.DataMgr.Maps;
    if(maps.Length<200 || maps.Length>512)return false;
    bool[] seen(200,false);
    int total=0,hits=0;
    for(uint i=0;i<maps.Length;i++){
        auto m=maps[i];
        if(m is null)continue;
        string label=string(m.NameForUi);
        if(label.Length!=3)continue;
        int n=0;
        for(uint j=0;j<3;j++){
            if(label[j]<48 || label[j]>57){n=0;break;}
            n=n*10+int(label[j])-48;
        }
        if(n<1 || n>200)continue;
        if(seen[n-1] || m.MapUid=="")return false;
        seen[n-1]=true;total++;
        if(m.MapUid==target.MapUid){
            if(label!=string(target.NameForUi) || m.CollectionName!=target.CollectionName)return false;
            hits++;
        }
    }
    return total==200 && hits==1;
}
void Restore(){
    if(temporary=="")return;
    auto c=Sole();
    if(c !is null && c.SkinName==temporary && c.PrimaryColor==priorPaint){
        c.SkinName=priorSkin;
        if(c.SkinName==priorSkin && c.PrimaryColor==priorPaint){
            temporary="";priorSkin="";print("[ReSpray] Game paint restored");return;
        }
    }
    temporary="";priorSkin="";locked=true;
    print("[ReSpray] Skin changed or unavailable. Check Garage before continuing.");
}
void TrackStep(){
    if(locked)return;
    if(temporary=="" && route==0 && canyonChoice=="" && lagoonChoice=="" && stadiumChoice=="" && valleyChoice=="")return;
    if(temporary!=""){
        auto a=cast<CTrackMania>(GetApp());
        if(a is null || a.ManiaPlanetScriptAPI is null || a.EditorBase !is null){ForgetRoute();Restore();return;}
        auto api=a.ManiaPlanetScriptAPI;
        auto pg=a.CurrentPlayground;
        int ctx=int(api.ActiveContext);
        if(!loading && ctx==16 && MenuReady() && PageKind()==3 &&
           Time::Now-since<1500 && a.MenuManager.SelectedChallengeInfo !is null &&
           a.MenuManager.SelectedChallengeInfo.CollectionName==collection &&
           a.MenuManager.SelectedChallengeInfo.MapUid==tripMap)return;
        if(ctx!=12 || Time::Now-since>20000){ForgetRoute();Restore();return;}
        loading=true;
        if(pg is null && a.Challenge is null && api.CurrentMap is null)return;
        if(a.Challenge is null || api.CurrentMap is null ||
           a.Challenge.CollectionName!=collection || api.CurrentMap.CollectionName!=collection ||
           ++attempts>90){ForgetRoute();Restore();return;}
        if(pg !is null && pg.GameTerminals.Length>1){ForgetRoute();Restore();return;}
        if(pg !is null && pg.GameTerminals.Length>0 && pg.GameTerminals[0] !is null &&
           pg.GameTerminals[0].ControlledPlayer !is null)Restore();
        return;
    }
    if(route==4){
        // A return straight to the same board may start a new selection.
        // A stale non-null selection cannot rearm it.
        auto game=cast<CTrackMania>(GetApp());
        if(game is null || game.ManiaPlanetScriptAPI is null || game.EditorBase !is null){
            ForgetRoute();return;
        }
        if(int(game.ManiaPlanetScriptAPI.ActiveContext)==12){
            loading=true;
            if(game.Challenge !is null && (game.Challenge.MapInfo is null ||
               game.Challenge.MapInfo.MapUid!=tripMap))ForgetRoute();
            return;
        }
        if(!loading){
            if(!MenuReady() || PageKind()!=3 || Time::Now-routeAt>1500)ForgetRoute();
            return;
        }
        if(!MenuReady() || PageKind()!=3){ForgetRoute();return;}
        route=3;routeAt=Time::Now;fresh=false;tripMap="";
    }
    if(!MenuReady()){ForgetRoute();return;}
    int page=PageKind();
    if(page==1){ForgetRoute();return;}
    if(excluded || !StandardView()){ForgetRoute();return;}
    if(page==2){
        if(route!=5)print("[ReSpray] Campaign grid detected");
        route=5;fresh=false;return;
    }
    if(page==4 && (route==5 || route==3)){route=5;fresh=false;return;}
    if(page!=3){ForgetRoute();return;}
    if(route==5){
        route=3;fresh=false;
        print("[ReSpray] Campaign track list detected");
    }
    if(route!=3)return;
    auto info=cast<CTrackMania>(GetApp()).MenuManager.SelectedChallengeInfo;
    if(info is null){fresh=true;return;}
    if(!fresh)return;
    ForgetRoute();
    int env=EnvironmentIndex(info.CollectionName);
    if(env<0 || info.CollectionName.ToLower()!=environments[env].ToLower())return;
    string name=Chosen(env);
    if(!OnBoard(info)){print("[ReSpray] No unique campaign match");return;}
    tripMap=info.MapUid;route=4;routeAt=Time::Now;loading=false;
    if(name=="")return;
    if(!Has(name,env)){print("[ReSpray] Missing skin ZIP. Check the car folder and restart Turbo.");return;}
    auto c=Sole();
    // Ignore saved choices from older builds on incompatible native paint.
    if(c is null || !SupportedPaint(c.SkinName) || c.SkinName!=ApprovedBase(env) || c.SkinName==name){
        print("[ReSpray] Check one player and reapply in Garage with Try Hard.");return;
    }
    priorSkin=string(c.SkinName);
    if(c.SkinName!=priorSkin){priorSkin="";return;}
    collection=info.CollectionName;priorPaint=c.PrimaryColor;
    since=Time::Now;attempts=0;loading=false;temporary=name;
    c.SkinName=name;
    if(c.SkinName!=name){temporary="";priorSkin="";locked=true;print("[ReSpray] Choice rejected");return;}
    print("[ReSpray] Solo selection accepted for "+environments[env]);
}
void EndTrip(){
    ForgetRoute();
    try{Restore();}catch{locked=true;temporary="";priorSkin="";print("[ReSpray] Check Garage before continuing.");}
}
#endif

#if TURBO
string active="";
bool opened=false,dirty=true,canApply=false;
CGameEditorBadgeScript@ owner;
CGameUILayer@ panel;
CGameBadgeScript@ original;
CGameBadgeScript@ sample;
bool allocated=false, entered=false, showing=false, suspended=false;
int pending=0, pressed=0, mesh=-1;
uint readyAt=0;
string status="";
string reason="", reported="";
bool armed=false, yieldedPaint=false;
uint reportAfter=0;

// Log only fixed categories. Do not include badge data, filenames or account details.
void Report(string state){
    if(state==reported || Time::Now<reportAfter)return;
    reported=state;
    reportAfter=Time::Now+1000;
    print("[ReSpray] Garage / "+state);
}
bool StandardView(){
    int w=Display::GetWidth(), h=Display::GetHeight();
    return w>0 && h>0 && Math::Abs(9*w-16*h)<=16;
}

bool Listed(CGameBadgeScript@ b){
    if(b is null || owner is null) return false;
    for(uint i=0;i<owner.Badges.Length;i++) if(owner.Badges[i] is b) return true;
    return false;
}
bool OwnPanel(){
    if(panel is null || owner is null) return false;
    for(uint i=0;i<owner.UILayers.Length;i++) if(owner.UILayers[i] is panel) return true;
    return false;
}
CGameEditorBadgeScript@ Garage(){
    auto app=GetApp();
    if(app.CurrentPlayground !is null) return null;
    auto e=cast<CGameEditorBadge>(app.EditorBase);
    if(e is null || e.ScriptAPI is null || e.ScriptAPI.Game !is e) return null;
    return e.ScriptAPI;
}
// Garage Paintwork owns a badge editor and a listed display badge.
// The number of native pages is incidental. Ignore hidden and unrelated layers.
string SceneIssue(){
    if(owner is null || owner !is Garage())return "NO BADGE EDITOR";
    if(owner.DisplayCurrentBadge is null)return "WAITING FOR BADGE";
    if(!Listed(owner.DisplayCurrentBadge))return "BADGE NOT LISTED";
    for(uint i=0;i<owner.UILayers.Length;i++){
        auto l=owner.UILayers[i];
        if(l is null || l is panel || !l.IsVisible || l.LocalPage is null)continue;
        return "";
    }
    return "NO VISIBLE GARAGE PAGE";
}
bool Ready(){return SceneIssue()=="";}
bool Unchanged(){
    return Listed(original) && original.SkinName==displayBase &&
      (showing ? Listed(sample) && owner.DisplayCurrentBadge is sample && sample.SkinName==active
               : owner.DisplayCurrentBadge is original);
}
// A visible picker does not grant permission to preview or save.
// Never rebind a running preview to a different native badge.
string PaintIssue(){
    if(locked)return "SAFETY LOCK ACTIVE";
    if(yieldedPaint)return "PAINT CHANGED / REOPEN GARAGE";
    if(armed && !Unchanged())return "DISPLAY BADGE CHANGED";
    auto game=cast<CGameManiaPlanet>(GetApp());
    if(game is null || game.UserManagerScript is null)return "WAITING FOR PLAYER";
    auto manager=game.UserManagerScript;
    if(manager.Users.Length!=1)return "ONE PLAYER REQUIRED";
    auto u=manager.Users[0];
    if(u is null || (manager.MainUser !is null && manager.MainUser !is u))return "PLAYER NOT CONFIRMED";
    auto config=u.Config;
    if(config is null)return "PLAYER CONFIG UNAVAILABLE";
    if(temporary!="")return "WAIT FOR CAR RESTORE";
    if(armed && config.SkinName!=configBase)return "CAR PAINT CHANGED";
    if(armed && (!(config.PrimaryColor==paint) || !(original.PrimaryColor==displayPaint)))
        return "PAINT COLOR CHANGED";
    return "";
}
void ReturnDisplay(){
    if(showing && owner !is null && owner is Garage() && Unchanged()){
        @owner.DisplayCurrentBadge=original;
        if(owner.DisplayCurrentBadge !is original){status="RESTORE FAILED";return;}
    }
    showing=false;
}
void Detach(){
    if(owner !is null && Garage() is owner){
        ReturnDisplay();
        if(Listed(sample) && owner.DisplayCurrentBadge !is sample && sample.SkinName==active)
            owner.BadgeDestroy(sample);
        if(OwnPanel()) owner.UILayerDestroy(panel);
    }
    configBase="Default";displayBase="";
    armed=false;yieldedPaint=false;reason="";reported="";reportAfter=0;
    @panel=null; @sample=null; @original=null; @owner=null;
    opened=false;dirty=true;pressed=0;canApply=false;
    active=""; mesh=-1;pending=0; allocated=false; entered=false; showing=false; suspended=false; status="";
}
void Preview(string name){
    if(!Unchanged() || !Has(name,filter-1)){status="SKIN UNAVAILABLE";return;}
    if(showing && active==name){status="PREVIEW   /   "+name;return;}
    if(showing) ReturnDisplay();
    if(showing) return;
    if(!allocated){
        allocated=true;
        uint count=owner.Badges.Length;
        auto b=owner.BadgeCreate();
        if(b is null || b is original || owner.Badges.Length!=count+1 || !Listed(b)){
            status="PREVIEW UNAVAILABLE";return;
        }
        @sample=b;
        owner.BadgeCopy(original,sample);
    }
    if(!Listed(sample)) return;
    active=name;
    sample.SkinName=name;
    if(!Listed(sample) || sample.SkinName!=name || !Unchanged()){status="PREVIEW UNAVAILABLE";return;}
    @owner.DisplayCurrentBadge=sample;
    showing=owner.DisplayCurrentBadge is sample;

    status=showing ? "PREVIEW   /   "+name : "PREVIEW UNAVAILABLE";
}

// The header, paired buttons and skin rows share a 94-unit column.
// Native XML is fixed. Only one pair of footer anchors is visible at a time.
// Keep paging and actions stationary when the last page has fewer skins.
const int slotCount=8+2*(perPage+2);
int GridSlot(int i){
    if(i<8)return i;
    int rows=Pages()>1?perPage+1:int(matches.Length);
    return i+2*rows;
}
int GridX(int slot){
    if(slot>=8)return (slot%2)*48;
    return slot==1 || slot==7?48:0;
}
int GridW(int slot){return slot>=2 && slot<=5?94:46;}
int GridTop(int slot){
    if(slot>=8)return 16+7*int((slot-8)/2);
    int row=slot<2?0:(slot<6?slot-1:5);
    return 8+7*row;
}
string PageXml(){
    string xml='<manialink version="3"><frame pos="45 79">';
    xml+='<quad pos="0 8" size="1 23" bgcolor="FC0"/>';
    xml+='<label id="LocalTitle" pos="4 7" size="94 7" textsize="3" textcolor="FFF" text="$i$oRESPRAY   $z$i/   SOLO CAMPAIGN"/>';
    xml+='<label id="LocalStatus" pos="4 -1" size="94 8" textsize="3" textcolor="FC0"/>';
    for(int slot=0;slot<slotCount;slot++){
        int anchor=4+GridX(slot)+GridW(slot)/2;
        bool primary=slot>=8 && slot%2==0;
        string tint=primary?"FC0F":(slot==1 || slot==3 || slot==5?"222F":"111F");
        string ink=primary?"111":(slot==1?"FC0":"FFF");
        xml+='<label id="Local'+slot+'" pos="'+anchor+' -'+(GridTop(slot)+3)+'.5" size="'+GridW(slot)+' 7" halign="center" valign="center" textsize="3" textcolor="'+ink+'" focusareacolor1="'+tint+'" focusareacolor2="'+(primary?"FE8F":"653F")+'" scriptevents="1" hidden="1"/>';
    }
    return xml+'</frame></manialink>';
}
string Current(){
    string choice=Chosen(filter-1);
    if(choice=="")return configBase=="Default"?"DEFAULT":"GAME PAINT";
    if(!MatchesBase(filter-1))return "PAUSED   /   REAPPLY";
    if(!Has(choice,filter-1))return "MISSING   /   "+choice;
    return choice;
}
void Refresh(){
    Scan();
    int idx=matches.Find(Chosen(filter-1));
    if(idx>=0)page=idx/perPage;
    status=matches.Length==0?"NO LOCAL SKINS":"";
}
void ResetPreview(){
    ReturnDisplay();canApply=false;
    pressed=0;pending=0;dirty=true;status="";
}
bool Guide(){return armed && !ForRace() && reason=="" && StandardView() && !UI::IsOverlayShown();}
string HeaderStatus(){
    if(!StandardView())return "USE 16:9 DISPLAY";
    if(UI::IsOverlayShown())return "CLOSE OPENPLANET   /   F3";
    if(reason!="")return reason;
    if(Guide() && (status=="" || status.StartsWith("PREVIEW   /")))return "Legendary Paintworks > Try Hard";
    if(status!="" && !(showing && !canApply && active==Chosen(filter-1) && ForRace() && MatchesBase(filter-1)))return status;
    if(mesh<0 && !opened)return "SELECT CAR IN BROWSE";
    if(Chosen(filter-1)!=""){
        if(!MatchesBase(filter-1) || !Has(Chosen(filter-1),filter-1))return Current();
        return "SOLO RACE   /   "+Current();
    }
    return "SAVED   /   "+Current();
}
bool overlayOpen=false;
string Row(int i){
    if(!StandardView())return "";
    if(i==0)return opened?"<   BACK":"BROWSE SKINS   >";
    if(i==1)return mesh<0 && !opened?"":environments[filter-1].ToUpper()+(mesh<0?"   >":"");
    if(!opened)return "";
    if(i>=2 && i<=5){
        int j=page*perPage+i-2;
        if(j>=int(matches.Length))return "";
        string name=matches[j];
        string mark=ForRace() && MatchesBase(filter-1) && name==Chosen(filter-1)?"*  ":(showing && active==name?">  ":"");
        return mark+name;
    }
    if(i==6 && page>0)return "<   PREV";
    if(i==7 && page+1<Pages())return "NEXT   >";
    if(!armed)return "";
    if(i==8 && ForRace() && showing && canApply)return "APPLY TO SOLO";
    if(i==9 && (Chosen(filter-1)!="" || (showing && ForRace())))return configBase=="Default"?"DEFAULT":"CLEAR";
    return "";
}
void DrawLabels(){
    if(!dirty || panel.LocalPage is null)return;
    auto title=cast<CGameManialinkLabel>(panel.LocalPage.GetFirstChild("LocalTitle"));
    if(title is null)return;
    bool chosen=armed && ForRace() && reason=="" && !overlayOpen && MatchesBase(filter-1) && Has(Chosen(filter-1),filter-1) && (!showing || active==Chosen(filter-1));
    title.SetText(chosen?"$i$oSAVED   $z$i/   START SOLO CAMPAIGN":Guide()?"$i$oPREVIEW ONLY   $z$i/   TO RACE":"$i$oRESPRAY   $z$i/   SOLO CAMPAIGN");
    // Hide the previous footer when switching car or list length.
    for(int slot=8;slot<slotCount;slot++){
        if(slot==GridSlot(8) || slot==GridSlot(9))continue;
        auto unused=panel.LocalPage.GetFirstChild("Local"+slot);
        if(unused is null)return;
        unused.Visible=false;
    }
    for(int i=0;i<=10;i++){
        string id=i==10?"LocalStatus":"Local"+GridSlot(i);
        auto c=cast<CGameManialinkLabel>(panel.LocalPage.GetFirstChild(id));
        if(c is null)return;
        string label=Caption(i==10?HeaderStatus():Row(i));
        c.Visible=label!="";
        if(!c.Visible)continue;
        // Keep filenames escaped. Markers come from Row, never from untrusted markup.
        if(i>=2 && i<=5){
            int j=page*perPage+i-2;
            if(j<int(matches.Length) && ((ForRace() && MatchesBase(filter-1) && matches[j]==Chosen(filter-1)) || (showing && active==matches[j])))label="$FC0$o"+label;
        }else if(i!=10)label="$i$o"+label;
        c.SetText(label);
    }
    dirty=false;
}
void Act(int a){
    dirty=true;
    if(UI::IsOverlayShown() || !StandardView())return;
    if(a==1){
        opened=!opened;
        ResetPreview();
        if(opened)Refresh();
        return;
    }
    if(!opened)return;
    if(a==2 && mesh<0){ResetPreview();filter=filter%4+1;Refresh();return;}
    if(a==7 && page>0){page--;return;}
    if(a==8 && page+1<Pages()){page++;return;}
    if(!armed || PaintIssue()!="" || !Unchanged() || !SourceOK()){ResetPreview();return;}
    if(a==9 || a==10){
        if(a==9 && (!ForRace() || !canApply || !showing || !Has(active,filter-1))){ResetPreview();return;}
        string nextChoice=a==9?active:"";
        ResetPreview();
        if(showing || !Unchanged() || !SourceOK() || PaintIssue()!=""){
            status="CHECK GAME PAINT";return;
        }
        Choose(filter-1,nextChoice);
        if(Chosen(filter-1)!=nextChoice){status="NOT SAVED / RETRY";return;}
        if(nextChoice!=""){
            print("[ReSpray] Saved Solo choice for "+environments[filter-1]);
        }
        return;
    }
    if(a<3 || a>6)return;
    int idx=page*perPage+a-3;
    if(idx>=int(matches.Length))return;
    string name=matches[idx];
    canApply=false;Preview(name);
    canApply=ForRace() && showing && active==name && (name!=Chosen(filter-1) || !MatchesBase(filter-1)) && Unchanged() && SourceOK();
}
// Native ManiaLink draws the buttons. Intercept just a paired left press/release
// on this layer. No global input capture, page script or navigation priority.
int Hit(int x,int y){
    if(dirty || !entered || suspended || UI::IsOverlayShown() || !Ready() || !OwnPanel() || !panel.IsVisible || panel.LocalPage is null) return 0;
    int w=Display::GetWidth(), h=Display::GetHeight();
    if(h<=0 || w<=0 || Math::Abs(9*w-16*h)>16) return 0;
    float mx=320.0f*x/w-160.0f, my=90.0f-180.0f*y/h;
    for(int i=0;i<10;i++){
        if(i==1 && (!opened || mesh>=0))continue;
        if(!armed && ((i>=2 && i<=5) || i>=8))continue;
        int slot=GridSlot(i);
        auto c=panel.LocalPage.GetFirstChild("Local"+slot);
        if(c is null || !c.Visible) continue;
        vec2 pos=vec2(49+GridX(slot),79-GridTop(slot));
        if(mx>=pos.x && mx<pos.x+GridW(slot) && my<=pos.y && my>pos.y-7) return i+1;
    }
    return 0;
}
UI::InputBlocking OnMouseButton(bool down,int button,int x,int y){
    if(UI::IsOverlayShown()){pressed=0;pending=0;return UI::InputBlocking::DoNothing;}
    if(button!=0) return UI::InputBlocking::DoNothing;
    if(down && owner is null){
        try{ObserveSolo(x,y);}catch{ForgetRoute();}
        return UI::InputBlocking::DoNothing;
    }
    int hit=Hit(x,y);
    if(down){
        pressed=hit;
        if(hit==0) return UI::InputBlocking::DoNothing;
    }else{
        int first=pressed; pressed=0;
        if(first==0) return UI::InputBlocking::DoNothing;
        if(first==hit) pending=first;
    }
    return UI::InputBlocking::Block;
}

void OnDestroyed(){EndTrip();Detach();}
void Update(float dt){
    try{
        TrackStep();
        auto api=Garage();
        if(api !is owner){
            Detach();
            @owner=api;
            readyAt=Time::Now+500;
        }
        if(owner is null || suspended || Time::Now<readyAt)return;
        string scene=SceneIssue();
        if(scene!=""){
            Report(scene);pending=0;pressed=0;
            if(OwnPanel())panel.IsVisible=false;
            return;
        }
        if(!entered){
            entered=true;
            mesh=EnvironmentIndex(owner.DisplayCurrentMeshId.GetName());
            filter=mesh<0?1:mesh+1;
            @panel=owner.UILayerCreate();
            if(panel is null){Report("CANNOT CREATE PANEL");suspended=true;return;}
            panel.ManialinkPage=PageXml();
            panel.IsVisible=true;dirty=true;
        }
        if(!OwnPanel()){
            Report("PANEL DETACHED");pending=0;pressed=0;suspended=true;ReturnDisplay();
            return;
        }
        if(!StandardView()){
            if(showing)ResetPreview();
            pending=0;pressed=0;
            if(reason!="USE 16:9 DISPLAY"){reason="USE 16:9 DISPLAY";dirty=true;}
            if(!panel.IsVisible){panel.IsVisible=true;dirty=true;}
            Report(reason);DrawLabels();return;
        }
        bool overlay=UI::IsOverlayShown();
        if(overlayOpen!=overlay){
            overlayOpen=overlay;pending=0;pressed=0;dirty=true;
        }
        string issue=PaintIssue();
        if(armed && issue!=""){
            ResetPreview();
            armed=false;
            yieldedPaint=true;
            Report(issue);
        }
        if(!armed && issue==""){
            @original=owner.DisplayCurrentBadge;
            armed=BeginSelection();
            if(!armed)issue="PAINT NOT CONFIRMED";
        }
        if(issue!=reason){
            reason=issue;dirty=true;pending=0;pressed=0;
        }
        if(panel.LocalPage is null)Report("WAITING FOR PANEL");
        else if(issue!="")Report(issue);
        else if(overlay)Report("OPENPLANET BLOCKS INPUT");
        else if(Guide())Report("PREVIEW ONLY / SELECT TRY HARD");
        else Report("READY");
        int nextMesh=EnvironmentIndex(owner.DisplayCurrentMeshId.GetName());
        if(mesh!=nextMesh){
            ResetPreview();mesh=nextMesh;
            if(mesh>=0)filter=mesh+1;
            if(opened)Refresh();
        }
        if(!panel.IsVisible){panel.IsVisible=true;dirty=true;}
        int action=pending;pending=0;
        if(action!=0)Act(action);
        DrawLabels();
    }catch{
        EndTrip();locked=true;pending=0;suspended=true;
        try{ReturnDisplay();if(OwnPanel())panel.IsVisible=false;}catch{}
        print("[ReSpray] stopped after a Garage context change");
    }
}
#endif

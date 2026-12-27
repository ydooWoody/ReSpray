#if TURBO
// Existing choices were approved on Default. The per-environment source
// is an equality guard only. Never write a saved setting back to the car.
[Setting hidden]
string canyonBase="Default";
[Setting hidden]
string valleyBase="Default";
[Setting hidden]
string stadiumBase="Default";
[Setting hidden]
string lagoonBase="Default";
string displayBase="", configBase="Default";
vec3 paint, displayPaint;
string ApprovedBase(int i){
    if(i==0)return canyonBase;
    if(i==1)return lagoonBase;
    if(i==2)return stadiumBase;
    if(i==3)return valleyBase;
    return "Default";
}
bool SupportedPaint(string name){return name=="Default" || name=="LTryhard";}
// Preview may use a copy of any badge. Only save against a proven native source.
bool ForRace(){return SupportedPaint(configBase) && configBase==displayBase;}
bool MatchesBase(int i){return ApprovedBase(i)==configBase;}
[Setting hidden]
string canyonChoice="";
[Setting hidden]
string valleyChoice="";
[Setting hidden]
string stadiumChoice="";
[Setting hidden]
string lagoonChoice="";
int EnvironmentIndex(string value){
    string n=value.ToLower();
    for(int i=0;i<4;i++){
        string e=environments[i].ToLower();
        if(n==e || n==e+"car" || n==e+"carce")return i;
    }
    return -1;
}
string Chosen(int i){
    if(i==0)return canyonChoice;
    if(i==1)return lagoonChoice;
    if(i==2)return stadiumChoice;
    if(i==3)return valleyChoice;
    return "";
}
void Choose(int i,string name){
    if(i<0 || i>=4 || (name!="" && !ForRace()))return;
    string baseName=name==""?"Default":configBase;
    if(Chosen(i)==name && ApprovedBase(i)==baseName)return;
    if(i==0)canyonBase=baseName;
    if(i==1)lagoonBase=baseName;
    if(i==2)stadiumBase=baseName;
    if(i==3)valleyBase=baseName;
    if(i==0)canyonChoice=name;
    if(i==1)lagoonChoice=name;
    if(i==2)stadiumChoice=name;
    if(i==3)valleyChoice=name;
    // Shutdown alone did not reliably flush a reset on the test PC.
    // This is called only on a changed Apply or Default in the Garage.
    Meta::SaveSettings();
}
CGameUserProfile@ Sole(){
    auto app=cast<CGameManiaPlanet>(GetApp());
    if(app is null)return null;
    auto m=app.UserManagerScript;
    if(m is null || m.Users.Length!=1)return null;
    auto u=m.Users[0];
    if(u is null || (m.MainUser !is null && m.MainUser !is u))return null;
    return u.Config;
}

// Badge and user paint are distinct native surfaces. Track each baseline
// independently. Nothing in the Garage assigns to the user's configuration.
bool BeginSelection(){
    auto c=Sole();
    if(c is null || original is null || temporary!="")return false;
    displayBase=string(original.SkinName);
    configBase=string(c.SkinName);
    paint=c.PrimaryColor;displayPaint=original.PrimaryColor;
    return original.SkinName==displayBase && c.SkinName==configBase;
}
bool SourceOK(){
    auto c=Sole();
    return c !is null && c.SkinName==configBase && c.PrimaryColor==paint;
}
#endif

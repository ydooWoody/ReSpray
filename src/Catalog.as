#if TURBO
// Index the chosen car only. Never extract or modify the archives.
string[] environments={"Canyon","Lagoon","Stadium","Valley"};
string[] names;
string[] keys;
string[] matches;
int filter=1,page=0;
const int perPage=4;
string Root(int env){
    return IO::FromUserGameFolder("Skins/Models/"+environments[env]+"CarCE/").Replace("\\","/");
}
bool SafeName(const string &in name){
    return name.Length>0 && name.Length<=128 && name.ToLower()!="default" &&
        !name.StartsWith(".") && !name.EndsWith(".") && !name.EndsWith(" ") &&
        !Regex::IsMatch(name,"^.*[\\x00-\\x1f\\\\/:*?\"<>|].*$");
}
bool Has(string name,int env){
    return SafeName(name) && IO::FileExists(Root(env)+name+".zip");
}
void FilterList(){
    matches.Resize(0);page=0;
    for(uint i=0;i<names.Length;i++){
        if(Has(names[i],filter-1))matches.InsertLast(names[i]);
    }
}
void Scan(){
    names.Resize(0);keys.Resize(0);
    for(int env=filter-1;env<filter;env++){
        string root=Root(env);
        if(!IO::FolderExists(root))continue;
        auto files=IO::IndexFolder(root,false);
        for(uint i=0;i<files.Length;i++){
            string f=files[i].Replace("\\","/");
            if(f.ToLower().StartsWith(root.ToLower()))f=f.SubStr(root.Length);
            if(!f.ToLower().EndsWith(".zip"))continue;
            string stem=f.SubStr(0,f.Length-4);
            if(!SafeName(stem) || keys.Find(stem.ToLower())>=0 || !Has(stem,env))continue;
            names.InsertLast(stem);keys.InsertLast(stem.ToLower());
        }
    }
    names.SortAsc();FilterList();
}
int Pages(){return matches.Length==0?1:1+(int(matches.Length)-1)/perPage;}
string Caption(string value){return value.Replace("$","$$");}
#endif

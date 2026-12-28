using System;
using System.IO;
using System.Threading;
using System.Reflection;
using System.Diagnostics;
using System.Windows.Forms;

class Setup {
 static int Main(string[] args){
  try{
   string action=args.Length==0?"--install":args[0];
   if(args.Length>2 || (action!="--install" && action!="--uninstall" && action!="--rollback"))return 2;
   string dir=args.Length==2?Path.GetFullPath(args[1]):Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),@"Programs\Raptor-Luncher");
   if(args.Length==0 && MessageBox.Show("Installer Raptor Luncher dans "+dir+" ?","Raptor Luncher",MessageBoxButtons.YesNo)!=DialogResult.Yes)return 2;
   bool owner;
   using(var gate=new Mutex(true,@"Local\Raptor-Luncher-v1",out owner)){
    if(!owner)return 3;
    string app=Path.Combine(dir,"RaptorLuncher.exe"), backup=app+".previous", marker=Path.Combine(dir,".raptor-luncher");
    bool managed=File.Exists(marker)&&File.ReadAllText(marker)=="raptor-luncher";
    if(!managed && (action!="--install" || File.Exists(app)||File.Exists(backup)||File.Exists(marker)))return 4;
    if(action=="--uninstall"){
     File.Delete(app);File.Delete(backup);File.Delete(marker);
     if(Directory.GetFileSystemEntries(dir).Length==0)Directory.Delete(dir);
     return 0;
    }
    Directory.CreateDirectory(dir);
    string stage=Path.Combine(dir,Guid.NewGuid()+".exe");
    try{
     if(action=="--rollback"){
      if(!File.Exists(backup))return 4;
      File.Copy(backup,stage);
     }else{
      using(var src=Assembly.GetExecutingAssembly().GetManifestResourceStream("portable"))
      using(var dest=new FileStream(stage,FileMode.CreateNew))src.CopyTo(dest);
     }
     if(!Healthy(stage))return 1;
     bool previous=File.Exists(app);
     if(previous)File.Replace(stage,app,backup);else File.Move(stage,app);
     try{
      if(!Healthy(app))throw new IOException();
      if(!managed)File.WriteAllText(marker,"raptor-luncher");
     }catch{
      if(previous)File.Replace(backup,app,null);else File.Delete(app);
      throw;
     }
     if(args.Length==0)MessageBox.Show("Installation terminée. Ouvrir "+app,"Raptor Luncher");
     return 0;
    }finally{if(File.Exists(stage))File.Delete(stage);}
   }
  }catch(Exception e){Console.Error.WriteLine(e.GetType().Name);return 1;}
 }
 static bool Healthy(string path){
  using(var p=Process.Start(new ProcessStartInfo(path,"--check-health"){UseShellExecute=false,CreateNoWindow=true})){
   return p.WaitForExit(30000)&&p.ExitCode==0;
  }
 }
}

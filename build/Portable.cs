using System;
using System.IO;
using System.Diagnostics;
using System.Reflection;
using System.Text;
using System.Threading;
using System.Windows.Forms;
class Portable {
 static Assembly self=Assembly.GetExecutingAssembly();
 static string Read(string name){
  using(var s=new StreamReader(self.GetManifestResourceStream(name)))return s.ReadToEnd();
 }
 static int Main(string[] args){
  Console.OutputEncoding=new UTF8Encoding(false);
  try{
   string arg=args.Length==0?"":args[0];
   if(args.Length>1)return 2;
   switch(arg){
    case "--version": Console.WriteLine(FileVersionInfo.GetVersionInfo(self.Location).ProductVersion);return 0;
    case "--raptor-info": Console.Write(Read("raptor.json"));return 0;
    case "--help":Console.WriteLine("--version --raptor-info --check-health --open-data-folder --help");return 0;
    case "--open-data-folder":
     Process.Start("explorer.exe","\""+Directory.CreateDirectory(Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),@"Raptor\raptor-luncher")).FullName+"\"");return 0;
    case "--check-health":case "":break;
    default:return 2;
   }
   bool owner;
   using(var gate=new Mutex(true,@"Local\Raptor-Luncher-v1",out owner)){
    if(arg==""&&!owner)return 3;
    string temp=Directory.CreateDirectory(Path.Combine(Path.GetTempPath(),"Raptor-"+Guid.NewGuid())).FullName;
    try{
     foreach(string name in self.GetManifestResourceNames()){
      using(var src=self.GetManifestResourceStream(name))
      using(var dest=new FileStream(Path.Combine(temp,name),FileMode.CreateNew))src.CopyTo(dest);
     }
     var start=new ProcessStartInfo(Path.Combine(Environment.SystemDirectory,@"WindowsPowerShell\v1.0\powershell.exe"),
      "-NoProfile -STA -File \""+Path.Combine(temp,"Luncher.ps1")+"\""+(arg==""?"":" -Health"));
     start.UseShellExecute=false;
     start.EnvironmentVariables["RAPTOR_LEGACY"]=Path.GetDirectoryName(self.Location);
     using(var p=Process.Start(start)){p.WaitForExit();return p.ExitCode;}
    }finally{Directory.Delete(temp,true);}
   }
  }catch(Exception e){Console.Error.WriteLine(e.GetType().Name);return 1;}
 }
}

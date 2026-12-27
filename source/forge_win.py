"""Run Sprite Forge with normal inherited Windows ACLs for staging in this workspace."""
import os,sys,runpy
old=os.mkdir
def mkdir(path,mode=0o777,**kwargs):
    old(path,0o777 if os.name=='nt' and mode==0o700 else mode,**kwargs)
os.mkdir=mkdir
sys.argv.pop(0)
sys.path.insert(0,os.path.dirname(sys.argv[0]))
runpy.run_path(sys.argv[0],run_name="__main__")
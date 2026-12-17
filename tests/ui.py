from PySide6.QtQuick import QQuickWindow
import os
os.environ['QT_QPA_PLATFORM']='offscreen'
from pathlib import Path
from PySide6.QtCore import QUrl, qInstallMessageHandler
from PySide6.QtGui import QGuiApplication
from PySide6.QtQml import QQmlApplicationEngine

app=QGuiApplication([])
engine=QQmlApplicationEngine()
errors=[]
qInstallMessageHandler(lambda level,ctx,msg:errors.append(msg))
# Match Hub.qml implicit sibling resolution. An explicit import hides QtQuick name collisions.
engine.loadData(b"""
import QtQuick
Window {
    id:w
    visible:true
    width:1280; height:720
    property string page:"Apps"
    property int region:0
    property TeyvatPalette theme: TeyvatPalette {region:w.region}
    property var settings:({motion:false,region:0,compact:false,opacity:92,dnd:false,wallpaper:""})
    property var metrics:({images:[],light:40,volume:32})
    property var apps:[{name:"Terminal",icon:""}]
    property var notes:[{appName:"Test",summary:"Message",body:"Body",actions:[{text:"Read"}]}]
    property var player:null
    property date now:new Date()
    property bool ready:true
    function icon(name){return ""}
    function change(k,v){}
    function send(k,v){}
    Bar { width:w.width; height:42; hub:w; activeId:1; occupied:[1,3]; outputName:"test" }
    DrawerPane { y:50; width:440; height:w.height-60; hub:w }
}
""",QUrl.fromLocalFile(str(Path(__file__).resolve().parents[1] / "teyvat" / "test.qml")))
if engine.rootObjects():
    win=engine.rootObjects()[0]
    for i,page in enumerate('Apps Control Journal Media Calendar Wallpapers Settings Power'.split()):
        win.setProperty('page',page)
        win.setProperty('region',i)
        for width in [1280,800,540]:
            win.setWidth(width)
            app.processEvents()
            assert not win.grabWindow().isNull()
else:
    errors.append('Load failed')
assert not errors, '\n'.join(errors[:25])
print("8 pages x 3 widths rendered")

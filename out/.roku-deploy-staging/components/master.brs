sub init()
        m.top.setFocus(true)
        m.notstarted=true
        m.master = m.top.findNode("menuGroup")
end sub

function onKeyEvent(key as String, press as Boolean) as Boolean
    if press and key = "down" and m.notstarted
        m.hello = CreateObject("roSGNode", "helloworld")
        m.top.appendChild(m.hello)
        m.hello.setFocus(true)
        m.top.removeChild(m.master)
        m.notstarted=false
    end if
end function
      

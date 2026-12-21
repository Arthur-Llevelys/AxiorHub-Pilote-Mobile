package com.axiorhub.pilote.mobile;

import java.net.URI;
import java.util.Locale;

final class Cabinet {
    static final String[] ROUTES={"/mobile?vue=file","/dossiers","/courriels","/echeances","/aujourdhui","/assistant","/mes-taches"};
    final String base, initial, host;
    private Cabinet(String root,String first,String hostname){base=root;initial=first;host=hostname;}
    static Cabinet parse(String input) {
        String s=input.trim();
        if(s.length()>600 || s.contains("\\") || s.contains("%")) throw new IllegalArgumentException();
        URI u=URI.create(s);
        if(!"https".equalsIgnoreCase(u.getScheme()) || u.getHost()==null || u.getRawUserInfo()!=null ||
           u.getRawFragment()!=null || u.getPort()==0 || u.getPort()>65535 || u.getRawAuthority().endsWith(":"))
            throw new IllegalArgumentException();
        String h=u.getHost().toLowerCase(Locale.ROOT);
        if(!h.matches("[a-z0-9][a-z0-9.-]*[a-z0-9]") || h.contains(".."))throw new IllegalArgumentException();
        String origin="https://"+h+(u.getPort()<0 || u.getPort()==443?"":":"+u.getPort());
        String p=u.getRawPath().replaceFirst("/$","");
        if(!p.matches("(/[A-Za-z0-9_~-][A-Za-z0-9_.~-]*)*"))throw new IllegalArgumentException();
        String q=u.getRawQuery();
        for(String suffix:new String[]{"/connexion/appareil","/appareil-distant"}) {
            if(p.endsWith(suffix)){
                if(q==null || !q.matches("jeton=[A-Za-z0-9_-]{43}"))throw new IllegalArgumentException();
                return new Cabinet(origin+p.substring(0,p.length()-suffix.length()),origin+p+"?"+q,h);
            }
        }
        if(q!=null && !(p.endsWith("/mobile") && q.equals("vue=file")))throw new IllegalArgumentException();
        for(String tail:new String[]{"/mobile","/aujourdhui","/connexion"}) {
            if(p.endsWith(tail)){p=p.substring(0,p.length()-tail.length());break;}
        }
        return new Cabinet(origin+p,origin+p+ROUTES[0],h);
    }
    boolean allows(String address) {
        if(address==null || address.indexOf('\\')>=0)return false;
        try {
            URI u=URI.create(address), b=URI.create(base);
            int port=u.getPort()<0?443:u.getPort(), basePort=b.getPort()<0?443:b.getPort();
            if(!"https".equalsIgnoreCase(u.getScheme()) || !host.equalsIgnoreCase(u.getHost()) ||
               u.getRawUserInfo()!=null || port!=basePort)return false;
            String p=u.getPath();
            if(p==null || p.indexOf('\\')>=0 || p.contains("//"))return false;
            for(String part:p.split("/"))if(part.equals("..") || part.equals("."))return false;
            return p.equals(b.getPath()) || p.startsWith(b.getPath()+"/");
        } catch(IllegalArgumentException ex){return false;}
    }
}

package com.axiorhub.pilote.mobile;
public class CabinetTest {
    static int n;
    static void check(boolean b){if(!b)throw new AssertionError("case "+(n+1));n++;}
    public static void main(String[] args) {
        String base="https://cabinet.example.test:8443/agent-courriel", token="A".repeat(43);
        Cabinet c=Cabinet.parse(base+"/mobile?vue=file");
        check(c.base.equals(base));check(c.initial.equals(base+"/mobile?vue=file"));
        for(String route:Cabinet.ROUTES)check(c.allows(base+route));
        for(String path:new String[]{"/appareil-distant","/connexion/appareil"}){
            String url=base+path+"?jeton="+token;
            Cabinet link=Cabinet.parse(url);check(link.base.equals(base));check(link.initial.equals(url));check(link.allows(url));
        }
        check(Cabinet.parse("https://cabinet.test/").base.equals("https://cabinet.test"));
        for(String bad:new String[]{"http://cabinet.test", "file:///tmp", "https://a@b.test","https://cabinet.test/#x",base+"?jeton=x",base+"/appareil-distant?jeton=x",base+"/../d",base+"//d"}){
            try {Cabinet.parse(bad);throw new AssertionError(bad);}catch(IllegalArgumentException ex){n++;}
        }
        for(String bad:new String[]{base+"x",base+"/../autre",base+"/%2e%2e/autre",base.replace(":8443",""),base.replace("https:","http:"),base.replace("cabinet.","autre."),"mailto:test@example.test"})check(!c.allows(bad));
        System.out.println("OK "+n+" controles de navigation");
    }
}

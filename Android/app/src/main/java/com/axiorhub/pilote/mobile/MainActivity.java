package com.axiorhub.pilote.mobile;

import android.app.*;
import android.content.*;
import android.graphics.*;
import android.graphics.drawable.GradientDrawable;
import android.net.Uri;
import android.net.http.SslError;
import android.os.*;
import android.text.InputType;
import android.view.*;
import android.webkit.*;
import android.widget.*;
import org.json.JSONObject;

@SuppressWarnings("deprecation")
public final class MainActivity extends Activity {
    private static final int NAVY=0xff112d43, TEAL=0xff006d65, LIGHT=0xfff1f6f7, MUTED=0xff456174;
    private static final int AUTH=81, FILE=82;
    private LinearLayout root;
    private WebView web;
    private ProgressBar progress;
    private TextView status;
    private Cabinet cabinet;
    private ValueCallback<Uri[]> upload;
    private long background;
    private boolean locked, asking, selecting, clearing;

    private int dp(int n){return Math.round(n*getResources().getDisplayMetrics().density);}
    private LinearLayout panel(int direction) {
        LinearLayout l=new LinearLayout(this);l.setOrientation(direction);return l;
    }
    private TextView text(String title,int size,int color,boolean bold){
        TextView t=new TextView(this); t.setText(title);t.setTextColor(color);t.setTextSize(size);
        t.setTypeface(Typeface.create("sans-serif",bold?Typeface.BOLD:Typeface.NORMAL));
        t.setPadding(dp(6),dp(8),dp(6),dp(8));return t;
    }
    private Button btn(String label,int color,int bg,View.OnClickListener action){
        Button b=new Button(this);b.setText(label);b.setAllCaps(false);b.setTextSize(14);
        b.setMinWidth(0);b.setMinimumWidth(0);b.setMinHeight(dp(48));b.setTextColor(color);
        b.setPadding(dp(3),dp(5),dp(3),dp(5));
        GradientDrawable shape=new GradientDrawable();shape.setColor(bg);shape.setCornerRadius(dp(12));
        b.setBackground(new android.graphics.drawable.RippleDrawable(android.content.res.ColorStateList.valueOf(0x2a8799a6),shape,null));
        b.setOnClickListener(action);return b;
    }
    private void fill(ViewGroup box,View child){box.addView(child,new LinearLayout.LayoutParams(-1,-2));}
    private SharedPreferences prefs(){return getSharedPreferences("pilote",MODE_PRIVATE);}
    private void toast(String message){Toast.makeText(this,message,Toast.LENGTH_LONG).show();}
    @Override public void onCreate(Bundle state) {
        super.onCreate(state);
        getWindow().addFlags(WindowManager.LayoutParams.FLAG_SECURE);
        getWindow().setStatusBarColor(NAVY);getWindow().setNavigationBarColor(NAVY);
        if(Build.VERSION.SDK_INT>=30)getWindow().setDecorFitsSystemWindows(false);
        root=panel(LinearLayout.VERTICAL);root.setBackgroundColor(NAVY);
        if(Build.VERSION.SDK_INT>=30) root.setOnApplyWindowInsetsListener((v,i)->{
            android.graphics.Insets a=i.getInsets(WindowInsets.Type.systemBars()|WindowInsets.Type.displayCutout()|WindowInsets.Type.ime());
            v.setPadding(a.left,a.top,a.right,a.bottom);return WindowInsets.CONSUMED;
        });
        setContentView(root);
        String saved=prefs().getString("base","");
        if(saved.isEmpty())setup();
        else {
            try {cabinet=Cabinet.parse(saved);lock();}
            catch(IllegalArgumentException ex){setup();}
        }
    }
    private void setup() {
        cabinet=null;locked=false;root.removeAllViews();
        ScrollView scroll=new ScrollView(this);scroll.setBackgroundColor(LIGHT);
        LinearLayout card=panel(LinearLayout.VERTICAL);card.setPadding(dp(22),dp(36),dp(22),dp(24));
        scroll.addView(card);root.addView(scroll,new LinearLayout.LayoutParams(-1,-1));
        ImageView icon=new ImageView(this);icon.setImageResource(getResources().getIdentifier("pilote","drawable",getPackageName()));
        card.addView(icon,dp(60),dp(60));
        fill(card,text("AXIORHUB   /   PILOTE",13,TEAL,true));
        fill(card,text("Relier mon cabinet",28,NAVY,true));
        fill(card,text("Ouvrez votre espace de travail depuis ce téléphone. Les traitements restent sur votre installation AxiorHub.",16,MUTED,false));
        fill(card,text("Adresse HTTPS ou invitation",15,NAVY,true));
        EditText url=new EditText(this);url.setHint("https://pilote.exemple.fr");url.setSingleLine(true);url.setTextColor(NAVY);url.setHintTextColor(MUTED);
        url.setInputType(InputType.TYPE_CLASS_TEXT|InputType.TYPE_TEXT_VARIATION_URI|InputType.TYPE_TEXT_FLAG_NO_SUGGESTIONS);
        url.setSaveEnabled(false);url.setImportantForAutofill(View.IMPORTANT_FOR_AUTOFILL_NO_EXCLUDE_DESCENDANTS);
        url.setImeOptions(android.view.inputmethod.EditorInfo.IME_FLAG_NO_PERSONALIZED_LEARNING|android.view.inputmethod.EditorInfo.IME_ACTION_DONE);
        fill(card,url);
        fill(card,text("Incluez le chemin de l’application, par exemple /agent-courriel. Vous pouvez aussi coller le lien du QR d’association.",14,MUTED,false));
        Button start=btn("Continuer",Color.WHITE,TEAL,v->{
            if(clearing)return;
            Cabinet c;
            try {c=Cabinet.parse(url.getText().toString());}
            catch(IllegalArgumentException ex){url.setError("Adresse HTTPS ou invitation AxiorHub invalide.");return;}
            new AlertDialog.Builder(this).setTitle("Vérifiez votre serveur").setMessage(c.base+"\n\nVérifiez ce domaine avant de saisir vos identifiants.")
              .setNegativeButton("Annuler",null).setPositiveButton("Ouvrir",(d,k)->{
                url.setText("");cabinet=c;lock();
              }).show();
        });
        fill(card,start);
        url.setOnEditorActionListener((v,id,e)->{start.performClick();return true;});
        fill(card,text("Accès privé • Le verrouillage du téléphone doit être configuré.",14,MUTED,false));
        fill(card,text("5.6.128  ·  Version d’essai",12,MUTED,false));
    }
    private void lock(){
        if(cabinet==null || asking)return;
        locked=true;
        if(web!=null)web.onPause();
        root.removeAllViews();
        LinearLayout box=panel(LinearLayout.VERTICAL);box.setPadding(dp(26),dp(44),dp(26),dp(16));box.setGravity(Gravity.CENTER_VERTICAL);
        root.addView(box,-1,-1);
        fill(box,text("AxiorHub Pilote",26,Color.WHITE,true));
        fill(box,text("Espace verrouillé",16,0xffbde6e1,false));
        fill(box,btn("Déverrouiller",NAVY,LIGHT,v->authenticate()));
        fill(box,btn("Oublier ce serveur",Color.WHITE,NAVY,v->forget()));
        authenticate();
    }
    private void authenticate(){
        if(asking)return;
        KeyguardManager km=getSystemService(KeyguardManager.class);
        Intent i=km.createConfirmDeviceCredentialIntent("AxiorHub Pilote","Déverrouillez votre espace de travail.");
        if(!km.isDeviceSecure() || i==null){toast("Configurez le verrouillage de votre téléphone pour continuer.");return;}
        asking=true;startActivityForResult(i,AUTH);
    }
    @Override protected void onStop(){
        super.onStop();if(!asking && !locked && cabinet!=null)background=SystemClock.elapsedRealtime();
    }
    @Override protected void onStart(){
        super.onStart();
        if(background>0 && SystemClock.elapsedRealtime()-background>=60000 && !locked && !selecting)lock();
        background=0;
    }
    @Override protected void onActivityResult(int request,int result,Intent data){
        super.onActivityResult(request,result,data);
        if(request==AUTH){
            asking=false;
            if(result==RESULT_OK && cabinet!=null){locked=false;open();}
        } else if(request==FILE){
            selecting=false;Uri selected=(result==RESULT_OK && data!=null)?data.getData():null;
            if(upload!=null){upload.onReceiveValue(selected!=null && "content".equals(selected.getScheme())?new Uri[]{selected}:null);upload=null;}
        }
    }
    @SuppressWarnings("SetJavaScriptEnabled")
    private void open(){
        root.removeAllViews();
        LinearLayout top=panel(LinearLayout.HORIZONTAL);top.setGravity(Gravity.CENTER_VERTICAL);
        top.addView(btn("Retour",Color.WHITE,NAVY,v->back()),dp(72),-2);
        TextView domain=text(cabinet.host,14,Color.WHITE,true);domain.setMaxLines(1);domain.setGravity(Gravity.CENTER);
        top.addView(domain,new LinearLayout.LayoutParams(0,-2,1));
        top.addView(btn("Menu",Color.WHITE,NAVY,v->menu()),dp(68),-2);fill(root,top);
        progress=new ProgressBar(this,null,android.R.attr.progressBarStyleHorizontal);
        root.addView(progress,-1,dp(3));
        status=text("",14,Color.WHITE,false);status.setVisibility(View.GONE);fill(root,status);
        boolean fresh=web==null;
        if(fresh){
            web=new WebView(this);web.setSaveEnabled(false);
            WebSettings s=web.getSettings();s.setJavaScriptEnabled(true);s.setDomStorageEnabled(true);
            s.setAllowFileAccess(false);s.setAllowContentAccess(false);s.setMixedContentMode(WebSettings.MIXED_CONTENT_NEVER_ALLOW);
            s.setCacheMode(WebSettings.LOAD_NO_CACHE);s.setSupportMultipleWindows(false);
            CookieManager.getInstance().setAcceptThirdPartyCookies(web,false);
            web.setWebViewClient(new WebViewClient(){
                @Override public boolean shouldOverrideUrlLoading(WebView w,WebResourceRequest r){
                    if(!r.isForMainFrame())return false;
                    boolean block=cabinet==null || !cabinet.allows(r.getUrl().toString());
                    if(block)toast("Ce lien sort de l’espace du cabinet.");
                    return block;
                }
                @Override public void onPageStarted(WebView w,String url,Bitmap favicon){
                    if(cabinet==null || !cabinet.allows(url)){w.stopLoading();notice("Navigation refusée.");return;}
                    status.setVisibility(View.GONE);
                }
                @Override public void onPageFinished(WebView w,String url){
                    CookieManager.getInstance().flush();
                    if(cabinet!=null && cabinet.allows(url) && !url.contains("jeton=")){
                        prefs().edit().putString("base",cabinet.base).apply();
                        if(cabinet.initial.contains("jeton=")){w.clearHistory();cabinet=Cabinet.parse(cabinet.base);}
                    }
                }
                @Override public void onReceivedError(WebView w,WebResourceRequest r,WebResourceError e){
                    if(r.isForMainFrame())notice("Serveur inaccessible. Vérifiez le réseau et l’adresse, puis ouvrez le menu.");
                }
                @Override public void onReceivedSslError(WebView w,SslErrorHandler h,SslError error){
                    h.cancel();notice("Certificat HTTPS refusé. Vérifiez l’adresse du cabinet.");
                }
                @Override public void onReceivedHttpError(WebView w,WebResourceRequest r,WebResourceResponse res){
                    if(r.isForMainFrame())notice("Réponse du serveur "+res.getStatusCode()+" · Vérifiez le lien ou le compte.");
                }
            });
            web.setWebChromeClient(new WebChromeClient(){
                @Override public void onProgressChanged(WebView w,int value){progress.setProgress(value);progress.setVisibility(value>=100?View.INVISIBLE:View.VISIBLE);}
                @Override public boolean onShowFileChooser(WebView w,ValueCallback<Uri[]> cb,FileChooserParams params){
                    if(locked || cabinet==null || !cabinet.allows(w.getUrl()) || upload!=null)return false;
                    Intent i=new Intent(Intent.ACTION_OPEN_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE).setType("*/*");
                    try{selecting=true;upload=cb;startActivityForResult(i,FILE);return true;}
                    catch(ActivityNotFoundException e){selecting=false;upload=null;return false;}
                }
            });
            web.setDownloadListener((u,a,h,m,n)->toast("Pour télécharger un document, ouvrez cet espace dans le navigateur du téléphone."));
        }
        if(web.getParent() instanceof ViewGroup)((ViewGroup)web.getParent()).removeView(web);
        root.addView(web,new LinearLayout.LayoutParams(-1,0,1));web.onResume();
        LinearLayout tabs=panel(LinearLayout.HORIZONTAL);tabs.setBackgroundColor(LIGHT);
        String[] names={"À relire","Dossiers","Courriels","Délais"};
        for(int i=0;i<4;i++){final int k=i;tabs.addView(btn(names[i],TEAL,LIGHT,v->go(k)),new LinearLayout.LayoutParams(0,-2,1));}
        fill(root,tabs);
        if(fresh)web.loadUrl(cabinet.initial);
    }
    private void notice(String t){status.setText(t);status.setVisibility(View.VISIBLE);}
    private void go(int index){if(!locked && cabinet!=null)web.loadUrl(cabinet.base+Cabinet.ROUTES[index]);}
    private void back(){if(web.canGoBack())web.goBack();else go(0);}
    @Override public void onBackPressed(){if(!locked && web!=null && web.canGoBack())web.goBack();else super.onBackPressed();}
    private void menu(){
        String[] actions={"Mon résumé","Aujourd’hui","Assistant","Mes tâches","Actualiser","Verrouiller","Ouvrir dans le navigateur","Oublier ce serveur"};
        new AlertDialog.Builder(this).setTitle("AxiorHub Pilote").setItems(actions,(d,i)->{
            if(i==0)summary();
            else if(i<=3)go(i+3);
            else if(i==4)web.reload();
            else if(i==5)lock();
            else if(i==6){
                try{startActivity(new Intent(Intent.ACTION_VIEW,Uri.parse(cabinet.base+Cabinet.ROUTES[0])));}
                catch(ActivityNotFoundException e){toast("Aucun navigateur disponible.");}
            } else forget();
        }).show();
    }
    private void summary(){
        if(!cabinet.allows(web.getUrl())){toast("Connectez-vous au cabinet.");return;}
        String endpoint=JSONObject.quote(cabinet.base+"/api440/mobile/summary");
        web.evaluateJavascript("(function(){fetch("+endpoint+",{mode:'same-origin',credentials:'same-origin',cache:'no-store',redirect:'error'})"+
          ".then(r=>r.json()).then(s=>{if(!Number.isInteger(s.drafts)||!Number.isInteger(s.deadlines)||!Number.isInteger(s.decisions))throw Error();"+
          "alert('Brouillons à valider · '+s.drafts+'\\nÉchéances proches · '+s.deadlines+'\\nPoints à décider · '+s.decisions);})"+
          ".catch(()=>alert('Résumé indisponible. Vérifiez votre connexion.'));})();",null);
    }
    private void forget(){
        new AlertDialog.Builder(this).setTitle("Oublier ce serveur ?").setMessage("La session locale sera effacée. Pour révoquer un appareil associé, retirez-le aussi dans les paramètres du cabinet.")
        .setNegativeButton("Garder",null).setPositiveButton("Oublier",(d,i)->{
            clearing=true;prefs().edit().clear().apply();
            if(web!=null){web.stopLoading();web.clearHistory();web.clearCache(true);release();}
            WebStorage.getInstance().deleteAllData();
            CookieManager.getInstance().removeAllCookies(done->{CookieManager.getInstance().flush();clearing=false;});
            setup();
        }).show();
    }
    private void release(){
        if(web==null)return;
        if(web.getParent() instanceof ViewGroup)((ViewGroup)web.getParent()).removeView(web);
        web.destroy();web=null;
    }
    @Override protected void onDestroy(){release();super.onDestroy();}
}

# Models used in the "Read to kids with Jacky" mobile app

```
                                      .:=+++++=-.           
                                    .-++++==--===-.         
                                   :=+=--:::::::-==:        
                                  -+==--==-::----:-=.       
                                 ====+%@@@&%+::-::::---:    
                                -===#@&==+@@@%=:::-:::--=. 
                               :===#@&-+%+*&&&=:------::-=. 
                               ===+&&**%%@*%@+:---------:-- 
                              :===*@&*+=-#%#%::----------:=.
                             .====%@@===:=%#+::----------:--
                             :===+%&@=.  =%#-:::---------:--
                            .====*%&@+:.:+&*:::::::------:--
                            -====+%&@%--=##+.:::::::::---:--
                           :=====+#%&@%**+**.::::::::::--:-.
                          -==--==+#%%&@@&&@*:-.::...::::-:- 
                         .--::===+*%%%&&@@@*:-...-:  .:::-: 
                             -====**%%%%%%&*.=...:=   .::-  
                            -==-==***%%%%%%#.---:=+.   :-.  
                          :-=---==+***#%%%%%-.=%###-   :.   
                         :------==+*****#%%%#::=#&&*.  .    
                             .=-==+*********#+.:-+#*+.      
                             .=-===************:.::::.      
                             .=-===***********#*            
                             :=-==+************#*.           
                             ---==+************#-           
                            .=--==+************#*           
                            :-----=*************#=          
                            --======++***********#-         
                           .========+++**********#*+*-      
                           ==========+*+**********#+*#+     
                          :===========*+*********##+==*-    
                          -===========+*+********##+===+    
                          ============+*+********#++===+    
                         .=============*=**++**+*#**===+.   
                         :=============*++*++**+*#+#+==+    
                         :=============*+++********#+===    
                         --============++****++**+*#+=+-    
                        .--============+***********#+=+:     
                        :--============+***********#+=+.    
                        :--============+***********#===     
                        .---===========+************=+:     
                        .----=-========***********#*=+      
                        :----=--======+***********#+=-      
                        ::---====-====************#=+.      
                       .-:---=--=-=-==***********#+=-       
                       :-:------==-==+***********#==        
                       -::------=--==***********#*=:        
                       -::-:-=------+***********#=:         
                      .::-:-------:=***********#+.          
                      .:-::---:----*************            
                      .:-:-:-::---*************=             
                       ::--::----+****+********-             
                       ::-::--:-+*****+******+*.             
                       ::::----*******+*****+#=              
                       :::----+*******=+**++*#.              
                       :::---=+******+=====***               
                       ::----=+******=++==++#+               
                       ::----=+*****+++::+==+:               
                       .::-=--+****+=-.  -++=                
                      :::-=-===****-.     *##-                
                    .-+--=-=+==***+       -##*                
                   :====--=+==-**#:   :-::.*##=---+=++.      
                 .===----====--=+=  .**#*#*###**#####+**+-    
               .-==----==-----.:*= .+#*#*###**#####+**+-    
             :-==----==--==--. -#+ *#=**+=:...:-=+*#*#%       
          .-===---====--==-=:  -**                .---*-      
     ..:-===----====--==--=:   =+*.                         
  .:-===---======---===--=:  =*+==**.                       
:=++==========----===--==:  =#*#=+*#+                       
 :---====-------===--===.   +*%**=%#+                       
   ---------=====---==:     :*@*-=&%-                       
   :-=========---===-.       :%.  *-                        
      ..::::.:----:           .                             
```

This repository contains model artifacts used by the app.

## Releases and model vocabularies

Releases publish the Dutch INT8 model as `.tar.bz2`, plus a separate
`bpe.vocab` for each language. The English ONNX model remains hosted
[upstream by Sherpa](https://huggingface.co/csukuangfj/sherpa-onnx-streaming-zipformer-en-20M-2023-02-17);
only its matching exported vocabulary is stored here. See the
[English vocabulary notes](sherpa-onnx-streaming-zipformer-en-20M-2023-02-17/README.md)
and [Dutch model notes](sherpa-onnx-streaming-zipformer-nl-25M-2026-11-29/README.md).
These vocabularies are model-specific and must be replaced together with the
corresponding model when its tokenizer changes.

Push a version tag such as `v1.0.0` to run the release workflow. It builds the
Dutch archive with the recognizer files at its root, publishes both vocabularies
separately, `SHA256SUMS`, and a schema-v2 `manifest.json` with the exact release
URLs, sizes and checksums. Copy the generated manifest to the app's manifest
host only after the release is available. Release
assets are immutable inputs to the manifest; publish a new tag for changes.

To build the same artifacts locally (requires `bash`, `tar`, `bzip2`,
`sha256sum` and `jq`):

```sh
bash scripts/build-release.sh /tmp/jacky-model-release OWNER/REPOSITORY v1.0.0
```

The Dutch files are part of this repository and must be present in the checkout
(with Git LFS files hydrated, if used).

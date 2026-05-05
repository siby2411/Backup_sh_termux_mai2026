#!/data/data/com.termux/files/usr/bin/bash

echo "🌐 Ouverture dans le navigateur : http://127.0.0.1:5000"
am start -a android.intent.action.VIEW -d "http://127.0.0.1:5000"

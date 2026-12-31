# Android derleme notlari

Bu depo Unity proje iskeletini barindiracaktir. GitHub Actions uzerinde Unity Android derlemesi icin:

1. Unity Editor surumu kesinlestirilir ve Android Build Support modulu etkinlestirilir.
2. Uygun Unity lisanslama yontemi secilir.
3. Lisans bilgileri yalnizca GitHub Actions Secrets olarak tanimlanir; repoya yazilmaz.
4. Workflow, Unity projesini Android APK olarak derler ve sonucu Actions artifact olarak saklar.
5. Artifact indirilip Android telefonda kurulum ve temel islev testleri yapilir.

Unity lisans/kimlik bilgileri olmadan derleme workflow'unun basarili olacagi garanti edilemez. Bu dosya talimat niteligindedir; APK derlemesi yapildigini gostermez.

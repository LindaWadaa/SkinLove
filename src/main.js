import { createApp } from 'vue'
import './style.css'
import App from './App.vue'

document.querySelectorAll('link[rel~="icon"]').forEach((icon) => icon.remove())
const skinLoveFavicon = document.createElement('link')
skinLoveFavicon.rel = 'icon'
skinLoveFavicon.type = 'image/png'
skinLoveFavicon.href = '/favicon.png?skinlove=20261121'
document.head.append(skinLoveFavicon)

createApp(App).mount('#app')

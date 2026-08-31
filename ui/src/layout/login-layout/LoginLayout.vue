<template>
  <div class="login-warp flex-center">
    <div class="login-container w-full h-full">
      <el-row class="container w-full h-full">
        <el-col :xs="0" :sm="0" :md="10" :lg="10" :xl="10" class="left-container">
          <div v-if="theme.themeInfo?.loginImage" class="login-image" :style="{ backgroundImage: `url(${loginImage})` }"></div>
          <div v-else class="login-default-bg w-full h-full flex flex-col justify-center items-center">
            <div class="brand-box text-center">
              <LogoIcon height="80px" class="brand-logo" />
              <h1 class="brand-title">煤小聪</h1>
              <p class="brand-subtitle">煤矿智能知识专家系统</p>
              <div class="brand-features mt-24">
                <span class="feature-tag">安全规程问答</span>
                <span class="feature-tag">技术手册检索</span>
                <span class="feature-tag">专家智能脑库</span>
              </div>
            </div>
          </div>
        </el-col>
        <el-col :xs="24" :sm="24" :md="14" :lg="14" :xl="14" class="right-container flex-center">
          <el-dropdown trigger="click" type="primary" class="lang" v-if="lang">
            <template #dropdown>
              <el-dropdown-menu class="w-180">
                <el-dropdown-item
                  v-for="(lang, index) in langList"
                  :key="index"
                  :value="lang.value"
                  @click="changeLang(lang.value)"
                  class="flex-between"
                >
                  <span :class="lang.value === user.getLanguage() ? 'primary' : ''">{{
                    lang.label
                  }}</span>

                  <el-icon
                    :class="lang.value === user.getLanguage() ? 'primary' : ''"
                    v-if="lang.value === user.getLanguage()"
                  >
                    <Check />
                  </el-icon>
                </el-dropdown-item>
              </el-dropdown-menu>
            </template>
            <el-button>
              {{ currentLanguage }}<el-icon class="el-icon--right"><arrow-down /></el-icon>
            </el-button>
          </el-dropdown>
          <slot></slot>
        </el-col>
      </el-row>
    </div>
  </div>
</template>
<script setup lang="ts">
import { computed } from 'vue'
import { getThemeImg } from '@/utils/theme'
import useStore from '@/stores'
import { useLocalStorage } from '@vueuse/core'
import { langList, localeConfigKey, getBrowserLang } from '@/locales/index'
import LogoIcon from '@/components/logo/LogoIcon.vue'

defineProps({
  lang: {
    type: Boolean,
    default: true,
  },
})
const { user, theme } = useStore()

const changeLang = (lang: string) => {
  useLocalStorage(localeConfigKey, getBrowserLang()).value = lang
  window.location.reload()
}

const currentLanguage = computed(() => {
  return langList.value?.filter((v: any) => v.value === user.getLanguage())?.[0]?.label
})

const fileURL = computed(() => {
  if (theme.themeInfo?.loginImage) {
    if (typeof theme.themeInfo?.loginImage === 'string') {
      return theme.themeInfo?.loginImage
    } else {
      return URL.createObjectURL(theme.themeInfo?.loginImage)
    }
  } else {
    return ''
  }
})

const loginImage = computed(() => {
  if (theme.themeInfo?.loginImage) {
    return `${fileURL.value}`
  } else {
    const imgName = getThemeImg(theme.themeInfo?.theme)
    const imgPath = `${window.MaxKB.prefix}/theme/${imgName}.jpg`
    const imageUrl = new URL(imgPath, import.meta.url).href
    return imageUrl
  }
})
</script>
<style lang="scss" scoped>
.login-warp {
  height: 100vh;
  background-color: #f8fafc;

  .left-container {
    height: 100%;
    position: relative;
    overflow: hidden;
  }

  .login-image {
    background-repeat: no-repeat;
    background-position: center;
    background-size: cover;
    width: 100%;
    height: 100%;
  }

  .login-default-bg {
    background: radial-gradient(circle at 10% 20%, rgba(13, 148, 136, 0.08) 0%, rgba(248, 250, 252, 1) 90%);
    border-right: 1px solid rgba(13, 148, 136, 0.05);
    display: flex;
    flex-direction: column;
    justify-content: center;
    align-items: center;
    
    .brand-box {
      padding: 0 40px;
      animation: fadeIn 0.8s ease-out;
      display: flex;
      flex-direction: column;
      align-items: center;
    }
    
    .brand-logo {
      color: var(--el-color-primary);
    }
    
    .brand-title {
      font-size: 32px;
      font-weight: 700;
      color: #0f766e;
      margin-top: 16px;
      margin-bottom: 8px;
      letter-spacing: 1px;
    }
    
    .brand-subtitle {
      font-size: 16px;
      color: #475569;
      font-weight: 400;
    }
    
    .brand-features {
      display: flex;
      gap: 12px;
      justify-content: center;
      margin-top: 32px;
      
      .feature-tag {
        font-size: 12px;
        color: #0d9488;
        background: rgba(13, 148, 136, 0.06);
        border: 1px solid rgba(13, 148, 136, 0.15);
        padding: 4px 12px;
        border-radius: 20px;
        font-weight: 500;
      }
    }
  }

  .right-container {
    position: relative;
    background-color: #ffffff;
    
    .lang {
      position: absolute;
      right: 20px;
      top: 20px;
    }
  }
}

@keyframes fadeIn {
  from {
    opacity: 0;
    transform: translateY(10px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}
</style>

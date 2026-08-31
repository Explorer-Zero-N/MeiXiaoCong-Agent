<template>
  <img v-if="theme.themeInfo?.loginLogo" :src="fileURL" alt="" height="45px" class="mr-8" />
  <template v-else>
    <div class="flex align-center cursor logo-full-container">
      <LogoIcon :height="height" class="logo-icon" />
      <span class="logo-text ml-8">煤小聪</span>
      <span class="logo-sub-text ml-8">煤矿智能知识专家系统</span>
    </div>
  </template>
</template>
<script setup lang="ts">
import { computed } from 'vue'
import useStore from '@/stores'
import LogoIcon from './LogoIcon.vue'
defineOptions({ name: 'LogoFull' })

defineProps({
  height: {
    type: String,
    default: '30px',
  },
})
const { theme } = useStore()

const fileURL = computed(() => {
  if (theme.themeInfo) {
    if (typeof theme.themeInfo?.loginLogo === 'string') {
      return theme.themeInfo?.loginLogo
    } else {
      return URL.createObjectURL(theme.themeInfo?.loginLogo)
    }
  } else {
    return ''
  }
})
</script>
<style lang="scss" scoped>
.logo-full-container {
  display: inline-flex;
  align-items: center;
  user-select: none;
  white-space: nowrap;
  .logo-text {
    font-size: 18px;
    font-weight: 600;
    color: var(--el-text-color-primary);
    letter-spacing: 0.5px;
    font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Arial, sans-serif;
  }
  .logo-sub-text {
    font-size: 12px;
    color: var(--app-text-color-secondary);
    border-left: 1px solid var(--el-border-color);
    padding-left: 8px;
    font-weight: 400;
  }
}
</style>

import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["slide"]

  static values = {
    images: Array,
    interval: { type: Number, default: 30000 }
  }

  connect() {
    this.currentIndex = 0
    this.activeSlideIndex = 0
    this.timer = null
    this.connected = true

    if (this.imagesValue.length < 2) return
    if (this.slideTargets.length !== 2) return

    // Respeita usuários que preferem menos animações.
    this.reducedMotion = window.matchMedia(
      "(prefers-reduced-motion: reduce)"
    )

    if (this.reducedMotion.matches) {
      return
    }

    this.scheduleNext()

    console.log("[GPA] Slideshow do login iniciado")
  }

  disconnect() {
    this.connected = false

    if (this.timer) {
      clearTimeout(this.timer)
      this.timer = null
    }
  }

  scheduleNext() {
    if (!this.connected) return

    clearTimeout(this.timer)

    this.timer = setTimeout(() => {
      this.nextImage()
    }, this.intervalValue)
  }

  nextImage() {
    if (!this.connected) return

    if (document.hidden) {
      this.scheduleNext()
      return
    }

    const nextIndex =
      (this.currentIndex + 1) % this.imagesValue.length

    const nextImageUrl = this.imagesValue[nextIndex]

    const image = new Image()

    image.onload = () => {
      if (!this.connected) return

      const nextSlideIndex =
        this.activeSlideIndex === 0 ? 1 : 0

      const currentSlide =
        this.slideTargets[this.activeSlideIndex]

      const nextSlide =
        this.slideTargets[nextSlideIndex]

      // Primeiro prepara a próxima imagem.
      nextSlide.style.opacity = "0"
      nextSlide.style.backgroundImage = `url("${nextImageUrl}")`

      // Faz o navegador aplicar o estado inicial.
      void nextSlide.offsetWidth

      // Inicia a transição suave.
      nextSlide.style.opacity = "1"
      currentSlide.style.opacity = "0"

      this.currentIndex = nextIndex
      this.activeSlideIndex = nextSlideIndex

      this.scheduleNext()
    }

    image.onerror = () => {
      if (!this.connected) return

      console.warn(
        "[GPA] Não foi possível carregar a imagem:",
        nextImageUrl
      )

      this.currentIndex = nextIndex
      this.scheduleNext()
    }

    image.src = nextImageUrl
  }
}
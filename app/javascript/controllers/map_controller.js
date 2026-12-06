import { Controller } from "@hotwired/stimulus"
import L from "leaflet"

export default class extends Controller {
  static values = {
    markers: { type: Array, default: [] },
    centerLat: { type: Number, default: 39.6001 },
    centerLng: { type: Number, default: -8.3895 },
    zoom: { type: Number, default: 17 },
    picker: { type: Boolean, default: false }
  }

  static targets = ["canvas", "latInput", "lngInput", "buildingSelect"]

  connect() {
    if (!this.hasCanvasTarget) return

    const initialLat = this.initialLatitude()
    const initialLng = this.initialLongitude()

    this.map = L.map(this.canvasTarget).setView([initialLat, initialLng], this.zoomValue)

    L.tileLayer("https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png", {
      attribution: "&copy; OpenStreetMap contributors",
      maxZoom: 20
    }).addTo(this.map)

    if (this.pickerValue) {
      this.setupPicker(initialLat, initialLng)
    } else {
      this.renderMarkers()
    }
  }

  disconnect() {
    if (this.map) {
      this.map.remove()
      this.map = null
    }
  }

  selectBuilding() {
    if (!this.pickerValue || !this.hasBuildingSelectTarget) return

    const selected = this.buildingSelectTarget.selectedOptions[0]
    if (!selected) return

    const lat = parseFloat(selected.dataset.lat)
    const lng = parseFloat(selected.dataset.lng)
    if (!Number.isFinite(lat) || !Number.isFinite(lng)) return

    this.updatePickerPosition(lat, lng)
    this.map.setView([lat, lng], 18)
  }

  setupPicker(lat, lng) {
    this.pickerMarker = L.marker([lat, lng], {
      icon: this.pinIcon("#0f4c81"),
      draggable: true
    }).addTo(this.map)

    this.pickerMarker.on("dragend", (event) => {
      const pos = event.target.getLatLng()
      this.writeCoordinateInputs(pos.lat, pos.lng)
    })

    this.map.on("click", (event) => {
      this.updatePickerPosition(event.latlng.lat, event.latlng.lng)
    })
  }

  updatePickerPosition(lat, lng) {
    if (this.pickerMarker) {
      this.pickerMarker.setLatLng([lat, lng])
    }
    this.writeCoordinateInputs(lat, lng)
  }

  writeCoordinateInputs(lat, lng) {
    if (this.hasLatInputTarget) this.latInputTarget.value = lat.toFixed(6)
    if (this.hasLngInputTarget) this.lngInputTarget.value = lng.toFixed(6)
  }

  renderMarkers() {
    const bounds = []

    this.markersValue.forEach((item) => {
      const marker = L.marker([item.lat, item.lng], {
        icon: this.pinIcon(item.color || "#dc3545")
      }).addTo(this.map)

      const container = document.createElement("div")
      container.className = "small"

      const title = document.createElement("div")
      title.className = "fw-semibold mb-1"
      title.textContent = item.title
      container.appendChild(title)

      const meta = document.createElement("div")
      meta.className = "text-muted mb-2"
      meta.textContent = `${item.building} • ${item.location} • ${item.status_label}`
      container.appendChild(meta)

      const link = document.createElement("a")
      link.href = item.url
      link.className = "btn btn-sm btn-primary text-white"
      link.textContent = "View Issue"
      container.appendChild(link)

      marker.bindPopup(container)
      bounds.push([item.lat, item.lng])
    })

    if (bounds.length > 1) {
      this.map.fitBounds(bounds, { padding: [36, 36], maxZoom: 18 })
    } else if (bounds.length === 1) {
      this.map.setView(bounds[0], 18)
    }
  }

  pinIcon(color) {
    return L.divIcon({
      className: "campus-pin-wrapper",
      html: `<div class="campus-pin" style="background-color: ${color};"></div>`,
      iconSize: [24, 24],
      iconAnchor: [12, 24],
      popupAnchor: [0, -24]
    })
  }

  initialLatitude() {
    if (this.hasLatInputTarget && this.latInputTarget.value) {
      const parsed = parseFloat(this.latInputTarget.value)
      if (Number.isFinite(parsed)) return parsed
    }
    return this.centerLatValue
  }

  initialLongitude() {
    if (this.hasLngInputTarget && this.lngInputTarget.value) {
      const parsed = parseFloat(this.lngInputTarget.value)
      if (Number.isFinite(parsed)) return parsed
    }
    return this.centerLngValue
  }
}

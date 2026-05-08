<script lang="ts">
	import { onMount } from 'svelte'
	//	import { useTask } from '@threlte/core'

	import * as THREE from 'three'
	import vertexShader from '$components/shaders/vertex.glsl?raw'
	import fragmentShader from '$components/shaders/fragment.glsl?raw'
	onMount(() => {
		const U = (v: number) => ({ value: v })

		const renderer = new THREE.WebGLRenderer({ antialias: false })
		renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2))
		renderer.setSize(window.innerWidth, window.innerHeight)
		document.body.appendChild(renderer.domElement)

		const scene = new THREE.Scene()
		const camera = new THREE.OrthographicCamera(-1, 1, 1, -1, 0, 1)

		const mat = new THREE.ShaderMaterial({
			uniforms: {
				time: U(0.0),
				res: U(new THREE.Vector2(window.innerWidth, window.innerHeight)),
				uvScale: U(0.17),
				uvOffX: U(0.0),
				uvOffY: U(1.0),
				depthStep: U(0.5),
				rotSpeed: U(0.04),
				outerIter: U(70),
				innerIter: U(26),
				sInit: U(2.5),
				minFold: U(1.0),
				foldStr: U(23),
				foldOff: U(1.25),
				foldBX: U(2.65),
				foldBY: U(1.4),
				foldBZ: U(2.0),
				modScale: U(5.0),
				sLogMul: U(0.75),
				brightness: U(1260.0),
				hueOff: U(0.78),
				hueScale: U(2.55),
				satMult: U(-0.9)
			},

			vertexShader: vertexShader,

			fragmentShader: fragmentShader
		})

		scene.add(new THREE.Mesh(new THREE.PlaneGeometry(2, 2), mat))

		// Animated params
		const ANIM_DEFS = [
			{ key: 'depthStep', min: 0.01, max: 1, freq: 0.01, phase: 0.0 },
			{ key: 'foldBX', min: 0.1, max: 2.2, freq: 0.01, phase: 1.05 },
			{ key: 'foldBY', min: 3.5, max: 5.4, freq: 0.05, phase: 2.09 },
			{ key: 'foldOff', min: 3.0, max: 7.6, freq: 0.06, phase: 3.14 },
			{ key: 'hueOff', min: 0.5, max: 1.0, freq: 0.045, phase: 4.19 },
			{ key: 'hueScale', min: 3.2, max: 7.0, freq: 0.055, phase: 5.24 }
		]

		const ANIM_SPEED = 0.01
		// the Threlte way:
		//   useTask((delta) => {
		//     if (!mesh) return
		//     elapsed += delta
		//     mesh.rotation.y += delta * 0.5
		//   })
		let animationTime = 0
		const timer = new THREE.Timer() // better than the old THREE.Clock
		timer.connect(document)
		;(function animate() {
			requestAnimationFrame(animate)
			// Timer is stable within a frame after update(); call once per frame
			timer.update()

			const delta = timer.getDelta()
			animationTime += delta * ANIM_SPEED
			mat.uniforms.time.value = timer.getElapsed()

			for (const def of ANIM_DEFS) {
				const t = (Math.sin(animationTime * def.freq * Math.PI * 2 + def.phase) + 1) / 2
				const val = def.min + (def.max - def.min) * t
				mat.uniforms[def.key].value = val
			}

			renderer.render(scene, camera)
		})()

		window.addEventListener('resize', () => {
			renderer.setSize(window.innerWidth, window.innerHeight)
			mat.uniforms.res.value.set(window.innerWidth, window.innerHeight)
		})
	}) // end of onMount
</script>

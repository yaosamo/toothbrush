import SceneKit
import SwiftUI
import UIKit

/// 3D SceneKit brushing stage:
/// wide-open friendly 3D mouth with a tongue, upper/lower teeth arches that turn
/// pearl-white as they're brushed, 3D bacteria monsters that pop into bubbles,
/// and a 3D toothbrush that glides to each quadrant following `BrushingPlan`.
struct BrushingScene3DView: UIViewRepresentable {
    let plan: BrushingPlan
    let elapsed: TimeInterval

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        view.scene = context.coordinator.scene
        view.backgroundColor = UIColor(red: 0.74, green: 0.91, blue: 0.96, alpha: 1.0)
        view.antialiasingMode = .multisampling4X
        view.allowsCameraControl = false
        view.autoenablesDefaultLighting = false
        view.isPlaying = true
        return view
    }

    func updateUIView(_ uiView: SCNView, context: Context) {
        context.coordinator.update(plan: plan, elapsed: elapsed)
    }

    // MARK: - SceneKit Coordinator

    final class Coordinator {
        let scene = SCNScene()
        private let cameraNode = SCNNode()
        private let cameraTarget = SCNNode()
        private let brushNode = SCNNode()
        private let bubbleEmitterNode = SCNNode()

        private struct ToothEntry {
            let quadrant: BrushingPlan.Quadrant
            let indexInQuadrant: Int // 0 = front incisor, 3 = back molar
            let node: SCNNode
            let material: SCNMaterial
            var germs: [BrushingPlan.Surface: SCNNode]
            var cleaned: Set<BrushingPlan.Surface> = []
        }

        private var teeth: [ToothEntry] = []
        private var currentCameraPos = SCNVector3(0, 0.25, 3.6)
        private var currentLookAt = SCNVector3(0, -0.05, 0.2)
        private var currentBrushPos = SCNVector3(0.6, 0.5, 1.2)
        private var hasInitialized = false

        init() {
            setupLighting()
            setupCamera()
            setupMouthInterior()
            setupTeethAndGerms()
            setupToothbrush()
            setupBubbleParticles()
        }

        // MARK: - Scene Construction

        private func setupLighting() {
            let ambient = SCNNode()
            ambient.light = SCNLight()
            ambient.light?.type = .ambient
            ambient.light?.color = UIColor(white: 0.72, alpha: 1)
            ambient.light?.intensity = 650
            scene.rootNode.addChildNode(ambient)

            let key = SCNNode()
            key.light = SCNLight()
            key.light?.type = .directional
            key.light?.color = UIColor(red: 1.0, green: 0.98, blue: 0.95, alpha: 1)
            key.light?.intensity = 950
            key.position = SCNVector3(1.5, 2.8, 4.0)
            key.look(at: SCNVector3(0, 0, 0))
            scene.rootNode.addChildNode(key)

            let fill = SCNNode()
            fill.light = SCNLight()
            fill.light?.type = .omni
            fill.light?.color = UIColor(red: 0.85, green: 0.96, blue: 1.0, alpha: 1)
            fill.light?.intensity = 420
            fill.position = SCNVector3(-2.0, -0.5, 3.2)
            scene.rootNode.addChildNode(fill)
        }

        private func setupCamera() {
            cameraNode.camera = SCNCamera()
            cameraNode.camera?.fieldOfView = 46
            cameraNode.camera?.zNear = 0.1
            cameraNode.camera?.zFar = 30
            cameraNode.position = currentCameraPos
            scene.rootNode.addChildNode(cameraNode)

            cameraTarget.position = currentLookAt
            scene.rootNode.addChildNode(cameraTarget)

            let lookConstraint = SCNLookAtConstraint(target: cameraTarget)
            lookConstraint.isGimbalLockEnabled = true
            cameraNode.constraints = [lookConstraint]
        }

        private func setupMouthInterior() {
            // Soft pink dome behind the teeth
            let cavity = SCNSphere(radius: 2.35)
            cavity.segmentCount = 36
            let cavityMat = SCNMaterial()
            cavityMat.diffuse.contents = UIColor(red: 0.86, green: 0.47, blue: 0.53, alpha: 1)  // soft rosy pink, not a dark throat
            // Only the inside of the dome: its near half would otherwise cover the whole mouth.
            cavityMat.cullMode = .front
            cavityMat.lightingModel = .lambert
            cavity.materials = [cavityMat]
            let cavityNode = SCNNode(geometry: cavity)
            cavityNode.scale = SCNVector3(1.15, 0.95, 1.1)
            cavityNode.position = SCNVector3(0, 0, -0.65)
            scene.rootNode.addChildNode(cavityNode)

            // Soft coral lip frame
            let lipTorus = SCNTorus(ringRadius: 1.85, pipeRadius: 0.28)
            lipTorus.ringSegmentCount = 40
            lipTorus.pipeSegmentCount = 20
            let lipMat = SCNMaterial()
            lipMat.diffuse.contents = UIColor(red: 0.95, green: 0.45, blue: 0.42, alpha: 1)
            lipMat.roughness.contents = 0.38
            lipTorus.materials = [lipMat]
            let lipNode = SCNNode(geometry: lipTorus)
            lipNode.eulerAngles.x = .pi / 2
            lipNode.scale = SCNVector3(1.05, 1.0, 0.84)
            lipNode.position = SCNVector3(0, 0, 1.18)
            scene.rootNode.addChildNode(lipNode)

            // 3D Sculpted Pink Tongue with two rounded lobes + center crease
            let tongueMat = SCNMaterial()
            tongueMat.diffuse.contents = UIColor(red: 0.86, green: 0.27, blue: 0.38, alpha: 1)
            tongueMat.specular.contents = UIColor(white: 0.35, alpha: 1)
            tongueMat.shininess = 0.28

            let tongueGroup = SCNNode()
            tongueGroup.position = SCNVector3(0, -0.92, -0.05)

            for side: Float in [-1, 1] {
                let lobe = SCNSphere(radius: 0.62)
                lobe.segmentCount = 28
                lobe.materials = [tongueMat]
                let lobeNode = SCNNode(geometry: lobe)
                lobeNode.scale = SCNVector3(0.88, 0.42, 1.38)
                lobeNode.position = SCNVector3(side * 0.33, 0, 0.08)
                tongueGroup.addChildNode(lobeNode)
            }
            scene.rootNode.addChildNode(tongueGroup)


            // Upper & lower curved pink gum ridges
            let gumMat = SCNMaterial()
            gumMat.diffuse.contents = UIColor(red: 0.90, green: 0.44, blue: 0.56, alpha: 1)
            gumMat.roughness.contents = 0.45

            for isUpper in [true, false] {
                let y: Float = isUpper ? 0.78 : -0.78
                for i in 0..<18 {
                    let t = Float(i) / 17.0 // 0 = left molar, 1 = right molar
                    let p = archPosition(t: t, isUpper: isUpper, radialOffset: 0.0, yOffset: 0)
                    let gumSeg = SCNSphere(radius: 0.22)
                    gumSeg.materials = [gumMat]
                    let n = SCNNode(geometry: gumSeg)
                    n.scale = SCNVector3(1.1, 0.72, 1.1)
                    n.position = SCNVector3(p.x, y, p.z)
                    scene.rootNode.addChildNode(n)
                }
            }
        }

        private func setupTeethAndGerms() {
            // 4 quadrants x 4 chunky 3D teeth = 16 teeth total
            for q in BrushingPlan.Quadrant.allCases {
                for idx in 0..<4 {
                    // idx 0 = front incisor near midline, idx 3 = back molar
                    let t = toothArchT(quadrant: q, indexInQuadrant: idx)
                    let p = archPosition(t: t, isUpper: q.isUpper, radialOffset: 0, yOffset: 0)

                    let isMolar = idx >= 2
                    let w = CGFloat(Self.toothWidths[idx])
                    let h: CGFloat = isMolar ? 0.32 : 0.36
                    let d: CGFloat = isMolar ? 0.28 : 0.22

                    // Rounded, chunky, friendly teeth sitting edge to edge.
                    let box = SCNBox(width: w, height: h, length: d, chamferRadius: 0.11)
                    let mat = SCNMaterial()
                    mat.diffuse.contents = plaqueColor
                    mat.specular.contents = UIColor(white: 0.7, alpha: 1)
                    mat.shininess = 0.55
                    box.materials = [mat]

                    let toothNode = SCNNode(geometry: box)
                    toothNode.position = p
                    // Face outward along the jaw curve
                    let angle = atan2(p.x, p.z)
                    toothNode.eulerAngles.y = angle
                    scene.rootNode.addChildNode(toothNode)

                    // Add a cute 3D bacteria monster for each brushable surface
                    var germs: [BrushingPlan.Surface: SCNNode] = [:]
                    for surface in BrushingPlan.Surface.allCases {
                        let germ = makeGermNode(seed: q.rawValue * 12 + idx * 3 + surface.rawValue)
                        germ.position = surfaceLocalOffset(surface: surface, isUpper: q.isUpper)
                        germ.isHidden = true // Only shown on the active surface to keep it kid-friendly!
                        toothNode.addChildNode(germ)
                        germs[surface] = germ
                    }

                    teeth.append(ToothEntry(
                        quadrant: q,
                        indexInQuadrant: idx,
                        node: toothNode,
                        material: mat,
                        germs: germs
                    ))
                }
            }
        }

        private func makeGermNode(seed: Int) -> SCNNode {
            let root = SCNNode()
            let isYellow = seed % 2 == 1
            let bodyColor = isYellow
                ? UIColor(red: 0.96, green: 0.82, blue: 0.24, alpha: 1)
                : UIColor(red: 0.44, green: 0.84, blue: 0.24, alpha: 1)

            let bodyGeo = SCNSphere(radius: 0.095)
            bodyGeo.segmentCount = 16
            let bodyMat = SCNMaterial()
            bodyMat.diffuse.contents = bodyColor
            bodyMat.roughness.contents = 0.35
            bodyGeo.materials = [bodyMat]
            root.addChildNode(SCNNode(geometry: bodyGeo))

            // Cute tiny spikes/bumps around the germ
            for i in 0..<4 {
                let a = Float(i) * (.pi / 2) + 0.4
                let spike = SCNSphere(radius: 0.028)
                spike.materials = [bodyMat]
                let sn = SCNNode(geometry: spike)
                sn.position = SCNVector3(cos(a) * 0.085, sin(a) * 0.085, 0)
                root.addChildNode(sn)
            }

            // Goofy white + black cartoon eyes
            let whiteMat = SCNMaterial()
            whiteMat.diffuse.contents = UIColor.white
            let pupilMat = SCNMaterial()
            pupilMat.diffuse.contents = UIColor.black

            for side: Float in [-1, 1] {
                let eye = SCNSphere(radius: 0.026)
                eye.materials = [whiteMat]
                let eyeNode = SCNNode(geometry: eye)
                eyeNode.position = SCNVector3(side * 0.032, 0.024, 0.078)
                root.addChildNode(eyeNode)

                let pupil = SCNSphere(radius: 0.014)
                pupil.materials = [pupilMat]
                let pupilNode = SCNNode(geometry: pupil)
                pupilNode.position = SCNVector3(side * 0.032, 0.024, 0.098)
                root.addChildNode(pupilNode)
            }

            // Gentle playful bobbing animation
            let bobUp = SCNAction.moveBy(x: 0, y: 0.025, z: 0, duration: 0.35)
            bobUp.timingMode = .easeInEaseOut
            let bobDown = bobUp.reversed()
            root.runAction(.repeatForever(.sequence([bobUp, bobDown])))

            return root
        }

        private func setupToothbrush() {
            // The game's own orange toothbrush: head + tapered neck + handle
            let bodyMat = SCNMaterial()
            bodyMat.diffuse.contents = UIColor(red: 1.0, green: 0.54, blue: 0.24, alpha: 1)
            bodyMat.specular.contents = UIColor(white: 0.5, alpha: 1)
            bodyMat.shininess = 0.4

            let whiteMat = SCNMaterial()
            whiteMat.diffuse.contents = UIColor.white
            whiteMat.roughness.contents = 0.3

            let blueBristleMat = SCNMaterial()
            blueBristleMat.diffuse.contents = UIColor(red: 0.24, green: 0.76, blue: 0.98, alpha: 1)

            // Compact oval brush head (at local origin so bristles touch target point!)
            let headGeo = SCNCapsule(capRadius: 0.14, height: 0.50)
            headGeo.materials = [bodyMat]
            let headNode = SCNNode(geometry: headGeo)
            headNode.eulerAngles.z = .pi / 2
            headNode.scale = SCNVector3(1.0, 1.0, 0.55)
            brushNode.addChildNode(headNode)

            // Crisp white + blue tufted bristles on the front (-Z) side of the head
            for row in -1...1 {
                for col in -2...2 {
                    let tuft = SCNCylinder(radius: 0.024, height: 0.16)
                    tuft.materials = [(row == 0 && abs(col) <= 1) ? blueBristleMat : whiteMat]
                    let tn = SCNNode(geometry: tuft)
                    tn.eulerAngles.x = .pi / 2
                    tn.position = SCNVector3(Float(col) * 0.075, Float(row) * 0.052, -0.10)
                    brushNode.addChildNode(tn)
                }
            }

            // Tapered neck extending along -X
            let neck = SCNCylinder(radius: 0.085, height: 1.65)
            neck.materials = [bodyMat]
            let neckNode = SCNNode(geometry: neck)
            neckNode.eulerAngles.z = .pi / 2
            neckNode.position = SCNVector3(-0.98, 0, 0)
            brushNode.addChildNode(neckNode)

            // Chunky handle
            let handle = SCNCapsule(capRadius: 0.16, height: 1.9)
            handle.materials = [bodyMat]
            let handleNode = SCNNode(geometry: handle)
            handleNode.eulerAngles.z = .pi / 2
            handleNode.position = SCNVector3(-2.55, 0, 0)
            brushNode.addChildNode(handleNode)

            brushNode.position = currentBrushPos
            scene.rootNode.addChildNode(brushNode)
        }

        private func setupBubbleParticles() {
            let ps = SCNParticleSystem()
            ps.birthRate = 26
            ps.particleLifeSpan = 0.65
            ps.particleSize = 0.065
            ps.particleSizeVariation = 0.035
            ps.particleColor = UIColor(red: 0.94, green: 0.99, blue: 1.0, alpha: 0.88)
            ps.spreadingAngle = 70
            ps.particleVelocity = 0.35
            ps.particleVelocityVariation = 0.2
            ps.emitterShape = SCNSphere(radius: 0.16)
            ps.blendMode = .alpha
            bubbleEmitterNode.addParticleSystem(ps)
            bubbleEmitterNode.position = SCNVector3(0, 0, -0.12)
            brushNode.addChildNode(bubbleEmitterNode)
        }

        // MARK: - Per-Frame Update Driven by BrushingPlan

        func update(plan: BrushingPlan, elapsed: TimeInterval) {
            guard let step = plan.step(at: elapsed) else {
                // Finished: celebrate with wide smile view and hide brush
                brushNode.isHidden = true
                smoothMoveCamera(to: SCNVector3(0, 0.05, 3.85), lookAt: SCNVector3(0, 0, 0.1))
                for i in teeth.indices {
                    teeth[i].material.diffuse.contents = cleanColor
                    for (_, g) in teeth[i].germs { g.isHidden = true }
                }
                return
            }

            brushNode.isHidden = false

            // Progress 0...1 within the current (quadrant, surface) step
            let surfaceDuration = plan.quadrantDuration / Double(BrushingPlan.Surface.allCases.count)
            let inQuadrant = elapsed - Double(step.quadrant.rawValue) * plan.quadrantDuration
            let inSurface = inQuadrant - Double(step.surface.rawValue) * surfaceDuration
            let surfaceProgress = Float(min(1, max(0, inSurface / surfaceDuration)))

            // Sweep smoothly from front->back or back->front depending on surface 
            let sweepIdxFloat: Float = {
                switch step.surface {
                case .outside: return 3.0 * (1.0 - surfaceProgress) // back molar -> front middle
                case .inside:  return 3.0 * surfaceProgress         // front middle -> back molar
                case .chewing: return 3.0 * (1.0 - surfaceProgress) // back molar -> front middle
                }
            }()

            let activeT = toothArchT(quadrant: step.quadrant, indexInQuadrant: sweepIdxFloat)
            let radialOff: Float = step.surface == .outside ? 0.32 : (step.surface == .inside ? -0.32 : 0.0)
            let yOff: Float = step.surface == .chewing ? (step.quadrant.isUpper ? -0.30 : 0.30) : 0.0
            let targetBrushPos = archPosition(t: activeT, isUpper: step.quadrant.isUpper, radialOffset: radialOff, yOffset: yOff)

            // Smooth non-shaking brush glide!
            let alpha: Float = hasInitialized ? 0.18 : 1.0
            currentBrushPos = lerp(currentBrushPos, targetBrushPos, alpha)
            brushNode.position = currentBrushPos

            // Orient bristles cleanly toward the active tooth surface
            let targetYaw = atan2(targetBrushPos.x, targetBrushPos.z)
            let handleFlip: Float = step.quadrant.isRight ? .pi : 0
            switch step.surface {
            case .outside:
                brushNode.eulerAngles = SCNVector3(0, targetYaw * 0.4 + handleFlip * 0.15, step.quadrant.isUpper ? -0.25 : 0.25)
            case .inside:
                brushNode.eulerAngles = SCNVector3(0, targetYaw * 0.3 + .pi * 0.85, step.quadrant.isUpper ? 0.25 : -0.25)
            case .chewing:
                brushNode.eulerAngles = SCNVector3(step.quadrant.isUpper ? -.pi / 2.2 : .pi / 2.2, targetYaw * 0.35, 0)
            }

            // Smooth 3D camera framing (tilts to show upper/lower & outside/inside/chewing clearly!)
            let sideX: Float = step.quadrant.isRight ? 0.55 : -0.55
            let camY: Float = {
                switch (step.quadrant.isUpper, step.surface) {
                case (true, .outside):  return 0.35
                case (true, .inside):   return -0.75
                case (true, .chewing):  return -0.85
                case (false, .outside): return -0.35
                case (false, .inside):  return 0.75
                case (false, .chewing): return 0.85
                }
            }()
            let camPos = SCNVector3(sideX * 0.75, camY, 3.25)
            let lookTarget = SCNVector3(sideX * 0.45, step.quadrant.isUpper ? 0.42 : -0.42, 0.25)
            smoothMoveCamera(to: camPos, lookAt: lookTarget, instant: !hasInitialized)
            hasInitialized = true

            // Update tooth cleanliness & pop 3D bacteria monsters as brush passes them!
            for i in teeth.indices {
                let isCurrentQ = teeth[i].quadrant == step.quadrant
                let qDone = plan.isDone(teeth[i].quadrant, at: elapsed)

                if qDone {
                    teeth[i].cleaned = Set(BrushingPlan.Surface.allCases)
                } else if isCurrentQ {
                    // Mark earlier surfaces in this quadrant cleaned
                    for prevS in BrushingPlan.Surface.allCases where prevS.rawValue < step.surface.rawValue {
                        teeth[i].cleaned.insert(prevS)
                    }
                    // Mark tooth cleaned when brush passes it!
                    let toothF = Float(teeth[i].indexInQuadrant)
                    let passed: Bool = (step.surface == .inside)
                        ? (sweepIdxFloat >= toothF - 0.15)
                        : (sweepIdxFloat <= toothF + 0.15)
                    if passed && !teeth[i].cleaned.contains(step.surface) {
                        teeth[i].cleaned.insert(step.surface)
                        if let germ = teeth[i].germs[step.surface], !germ.isHidden {
                            let pop = SCNAction.sequence([
                                .scale(to: 1.5, duration: 0.08),
                                .scale(to: 0.01, duration: 0.14),
                                .hide()
                            ])
                            germ.runAction(pop)
                        }
                    }
                }

                // Update tooth visual whiteness
                let cleanRatio = CGFloat(teeth[i].cleaned.count) / 3.0
                teeth[i].material.diffuse.contents = blendColor(plaqueColor, cleanColor, t: cleanRatio)

                // Show germs only on the active quadrant & active surface if not yet cleaned
                for (s, germ) in teeth[i].germs {
                    let shouldShow = isCurrentQ && s == step.surface && !teeth[i].cleaned.contains(s)
                    if shouldShow && germ.isHidden {
                        germ.scale = SCNVector3(1, 1, 1)
                        germ.isHidden = false
                    } else if !shouldShow && !teeth[i].cleaned.contains(s) {
                        germ.isHidden = true
                    }
                }
            }
        }

        // MARK: - Helpers

        private let plaqueColor = UIColor(red: 0.93, green: 0.89, blue: 0.70, alpha: 1)
        private let cleanColor = UIColor(red: 0.99, green: 1.0, blue: 1.0, alpha: 1)

        /// Mirror layout matching `BrushingView`: child's right (`isRight`) is on screen right (`t > 0.5`).
        private func toothArchT(quadrant: BrushingPlan.Quadrant, indexInQuadrant idx: Int) -> Float {
            toothArchT(quadrant: quadrant, indexInQuadrant: Float(idx))
        }

        /// Tooth widths from the front tooth (0) to the back molar (3), and the hairline seam between them.
        /// Teeth are laid edge to edge along the jaw so there are no gaps.
        static let toothWidths: [Float] = [0.31, 0.30, 0.34, 0.36]
        static let toothSeam: Float = 0.012
        /// Average radius of the jaw curve (see `archPosition`).
        static let archRadius: Float = 1.14

        /// Distance along the jaw from the front center to each tooth's center.
        static let toothCenters: [Float] = {
            var edge = toothSeam / 2, centers: [Float] = []
            for w in toothWidths {
                centers.append(edge + w / 2)
                edge += w + toothSeam
            }
            return centers
        }()

        private func toothArchT(quadrant: BrushingPlan.Quadrant, indexInQuadrant idx: Float) -> Float {
            // Fractional indexes (the brush sweeping between teeth) interpolate between tooth centers.
            let c = Self.toothCenters
            let i = min(max(idx, 0), Float(c.count - 1))
            let lo = Int(i.rounded(.down)), hi = min(lo + 1, c.count - 1)
            let arc = c[lo] + (c[hi] - c[lo]) * (i - Float(lo))
            let span = arc / Self.archRadius / Float.pi  // radians of jaw -> fraction of the half-circle t
            return quadrant.isRight ? (0.5 + span) : (0.5 - span)
        }

        /// 3D horseshoe curve for upper or lower jaw.
        private func archPosition(t: Float, isUpper: Bool, radialOffset: Float, yOffset: Float) -> SCNVector3 {
            let angle = Float.pi - t * Float.pi // PI (screen left) -> PI/2 (front +Z) -> 0 (screen right)
            let rx: Float = 1.18 + radialOffset
            let rz: Float = 1.10 + radialOffset
            let x = -cos(angle) * rx
            let z = sin(angle) * rz - 0.18
            let y: Float = (isUpper ? 0.56 : -0.56) + yOffset
            return SCNVector3(x, y, z)
        }

        private func surfaceLocalOffset(surface: BrushingPlan.Surface, isUpper: Bool) -> SCNVector3 {
            switch surface {
            case .outside: return SCNVector3(0, 0, 0.17)
            case .inside:  return SCNVector3(0, 0, -0.17)
            case .chewing: return SCNVector3(0, isUpper ? -0.19 : 0.19, 0)
            }
        }

        private func smoothMoveCamera(to targetPos: SCNVector3, lookAt: SCNVector3, instant: Bool = false) {
            let a: Float = instant ? 1.0 : 0.08
            currentCameraPos = lerp(currentCameraPos, targetPos, a)
            currentLookAt = lerp(currentLookAt, lookAt, a)
            cameraNode.position = currentCameraPos
            cameraTarget.position = currentLookAt
        }

        private func lerp(_ a: SCNVector3, _ b: SCNVector3, _ t: Float) -> SCNVector3 {
            SCNVector3(
                a.x + (b.x - a.x) * t,
                a.y + (b.y - a.y) * t,
                a.z + (b.z - a.z) * t
            )
        }

        private func blendColor(_ a: UIColor, _ b: UIColor, t: CGFloat) -> UIColor {
            var r1: CGFloat = 0, g1: CGFloat = 0, b1: CGFloat = 0, a1: CGFloat = 0
            var r2: CGFloat = 0, g2: CGFloat = 0, b2: CGFloat = 0, a2: CGFloat = 0
            a.getRed(&r1, green: &g1, blue: &b1, alpha: &a1)
            b.getRed(&r2, green: &g2, blue: &b2, alpha: &a2)
            return UIColor(
                red: r1 + (r2 - r1) * t,
                green: g1 + (g2 - g1) * t,
                blue: b1 + (b2 - b1) * t,
                alpha: 1
            )
        }
    }
}

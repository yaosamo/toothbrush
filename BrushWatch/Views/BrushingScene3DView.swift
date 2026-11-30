import SceneKit
import SwiftUI
import UIKit

/// 3D SceneKit brushing stage:
/// wide-open friendly 3D mouth with a tongue, upper/lower teeth arches that turn
/// pearl-white as they're brushed, crowds of silly germs with funny exits when brushed,
/// and a 3D toothbrush that glides to each quadrant following `BrushingPlan`.
struct BrushingScene3DView: UIViewRepresentable {
    let plan: BrushingPlan
    let elapsed: TimeInterval
    /// Called once per germ brushed away.
    var onZap: () -> Void = {}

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
        context.coordinator.onZap = onZap
        context.coordinator.update(plan: plan, elapsed: elapsed)
    }

    // MARK: - SceneKit Coordinator

    final class Coordinator {
        let scene = SCNScene()
        var onZap: () -> Void = {}
        private let cameraNode = SCNNode()
        private let cameraTarget = SCNNode()
        private let brushNode = SCNNode()
        private let bubbleEmitterNode = SCNNode()

        private struct ToothEntry {
            let quadrant: BrushingPlan.Quadrant
            let indexInQuadrant: Int // 0 = front incisor, 3 = back molar
            let node: SCNNode
            let material: SCNMaterial
            var germs: [BrushingPlan.Surface: [SCNNode]]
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
            cameraNode.camera?.fieldOfView = 60  // wide enough to keep the back molars (and their germs) in frame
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
                    // A little crowd of 2-3 silly germs on every surface.
                    var germs: [BrushingPlan.Surface: [SCNNode]] = [:]
                    for surface in BrushingPlan.Surface.allCases {
                        let base = q.rawValue * 40 + idx * 10 + surface.rawValue * 3
                        let count = (q.rawValue + idx + surface.rawValue) % 3 == 0 ? 3 : 2
                        for k in 0..<count {
                            let seed = base + k
                            let germ = makeGermNode(seed: seed)
                            var p = surfaceLocalOffset(surface: surface, isUpper: q.isUpper)
                            // Spread them across the tooth face.
                            let spread = (Float(k) - Float(count - 1) / 2) * 0.11
                            if surface == .chewing { p.x += spread; p.z += Float(seed % 3 - 1) * 0.05 }
                            else { p.x += spread; p.y += Float(seed % 3 - 1) * 0.05 }
                            germ.position = p
                            let size = 0.72 + Float(seed % 4) * 0.12
                            germ.scale = SCNVector3(size, size, size)
                            germ.name = "germ-\(seed)"
                            germ.isHidden = true
                            toothNode.addChildNode(germ)
                            germs[surface, default: []].append(germ)
                        }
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

        /// Five silly germ species: green blob, yellow blob, purple with horns, blue cyclops, pink with antennae.
        private func makeGermNode(seed: Int) -> SCNNode {
            let root = SCNNode()
            let species = seed % 5
            let colors: [UIColor] = [
                UIColor(red: 0.44, green: 0.84, blue: 0.24, alpha: 1),
                UIColor(red: 0.98, green: 0.82, blue: 0.24, alpha: 1),
                UIColor(red: 0.66, green: 0.42, blue: 0.95, alpha: 1),
                UIColor(red: 0.30, green: 0.68, blue: 0.98, alpha: 1),
                UIColor(red: 1.00, green: 0.52, blue: 0.72, alpha: 1),
            ]
            let bodyMat = SCNMaterial()
            bodyMat.diffuse.contents = colors[species]
            bodyMat.roughness.contents = 0.35
            let whiteMat = SCNMaterial(); whiteMat.diffuse.contents = UIColor.white
            let blackMat = SCNMaterial(); blackMat.diffuse.contents = UIColor.black

            let body = SCNSphere(radius: 0.095)
            body.segmentCount = 16
            body.materials = [bodyMat]
            let bodyNode = SCNNode(geometry: body)
            bodyNode.scale = SCNVector3(1.0, species == 1 ? 0.85 : 1.0, 0.9)
            root.addChildNode(bodyNode)

            // Bumps all round
            for i in 0..<5 {
                let a = Float(i) * (.pi * 2 / 5) + 0.3
                let bump = SCNSphere(radius: 0.026)
                bump.materials = [bodyMat]
                let n = SCNNode(geometry: bump)
                n.position = SCNVector3(cos(a) * 0.088, sin(a) * 0.088, 0)
                root.addChildNode(n)
            }

            switch species {
            case 2: // little horns
                for side: Float in [-1, 1] {
                    let horn = SCNCone(topRadius: 0, bottomRadius: 0.022, height: 0.07)
                    horn.materials = [whiteMat]
                    let n = SCNNode(geometry: horn)
                    n.position = SCNVector3(side * 0.05, 0.1, 0.02)
                    n.eulerAngles.z = -side * 0.4
                    root.addChildNode(n)
                }
            case 4: // wobbly antennae
                for side: Float in [-1, 1] {
                    let stalk = SCNCylinder(radius: 0.006, height: 0.09)
                    stalk.materials = [blackMat]
                    let n = SCNNode(geometry: stalk)
                    n.position = SCNVector3(side * 0.035, 0.12, 0.02)
                    n.eulerAngles.z = -side * 0.35
                    let tip = SCNSphere(radius: 0.017)
                    tip.materials = [bodyMat]
                    let t = SCNNode(geometry: tip)
                    t.position = SCNVector3(0, 0.05, 0)
                    n.addChildNode(t)
                    root.addChildNode(n)
                }
            default: break
            }

            // Eyes: one big one for the cyclops, two goofy ones otherwise. Pupils are named for the faint gag.
            let eyes: [(x: Float, r: CGFloat)] = species == 3 ? [(0, 0.04)] : [(-0.034, 0.026), (0.034, 0.026)]
            for e in eyes {
                let eye = SCNSphere(radius: e.r)
                eye.materials = [whiteMat]
                let eyeNode = SCNNode(geometry: eye)
                eyeNode.position = SCNVector3(e.x, 0.026, 0.078)
                root.addChildNode(eyeNode)
                let pupil = SCNSphere(radius: e.r * 0.52)
                pupil.materials = [blackMat]
                let pupilNode = SCNNode(geometry: pupil)
                pupilNode.name = "pupil"
                pupilNode.position = SCNVector3(e.x + Float(seed % 3 - 1) * 0.006, 0.026, 0.078 + Float(e.r) * 0.8)
                root.addChildNode(pupilNode)
            }

            // Cheeky grin
            let grin = SCNCapsule(capRadius: 0.011, height: 0.07)
            grin.materials = [blackMat]
            let grinNode = SCNNode(geometry: grin)
            grinNode.eulerAngles.z = .pi / 2
            grinNode.position = SCNVector3(0, -0.03, 0.086)
            root.addChildNode(grinNode)

            // Bob and wiggle at slightly different speeds so the crowd feels alive.
            let speed = 0.3 + Double(seed % 4) * 0.05
            let bobUp = SCNAction.moveBy(x: 0, y: 0.025, z: 0, duration: speed)
            bobUp.timingMode = .easeInEaseOut
            let wiggle = SCNAction.sequence([.rotateBy(x: 0, y: 0, z: 0.25, duration: speed), .rotateBy(x: 0, y: 0, z: -0.25, duration: speed)])
            root.runAction(.repeatForever(.group([.sequence([bobUp, bobUp.reversed()]), wiggle])))
            return root
        }

        // MARK: - Funny germ exits

        private static let zapWords = ["POP!", "BYE!", "EEK!", "NOOO!", "OUCH!", "SPLAT!", "WHEE!", "BLEH!", "OOF!", "MOMMY!"]

        /// Brushed away: one of five silly exits, a cartoon word, and a buzz.
        private func zap(_ germ: SCNNode) {
            let seed = Int(germ.name?.dropFirst(5) ?? "") ?? 0
            germ.removeAllActions()
            var at = germ.presentation.worldPosition
            // Nudge each word so germs going at the same time don't stack their words.
            at.x += Float(seed % 3 - 1) * 0.16
            at.y += Float(seed % 2) * 0.14
            showWord(Self.zapWords[(seed * 7 + teeth.count) % Self.zapWords.count], at: at)
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            // Reported after the current SwiftUI update; changing state during one is ignored.
            let report = onZap
            DispatchQueue.main.async { report() }

            let s = germ.scale.x
            func scaleTo(_ x: Float, _ y: Float, _ d: TimeInterval) -> SCNAction {
                let from = germ.scale
                return .customAction(duration: d) { n, t in
                    let k = Float(t / CGFloat(d))
                    n.scale = SCNVector3(from.x + (x * s - from.x) * k, from.y + (y * s - from.y) * k, from.z + (x * s - from.z) * k)
                }
            }
            let exit: SCNAction
            switch seed % 5 {
            case 0: // spins off into the air
                let side: CGFloat = seed % 2 == 0 ? 1 : -1
                exit = .group([.rotateBy(x: 0, y: 0, z: 4 * .pi * side, duration: 0.55),
                               .moveBy(x: 0.35 * side, y: 0.6, z: 0.35, duration: 0.55),
                               .scale(to: CGFloat(s) * 0.2, duration: 0.55)])
            case 1: // squashed flat like a pancake
                exit = .sequence([scaleTo(1.9, 0.12, 0.12), .wait(duration: 0.35), .fadeOut(duration: 0.25)])
            case 2: // rockets at the camera
                exit = .sequence([scaleTo(0.8, 1.3, 0.08),
                                  .group([.moveBy(x: 0, y: 0.15, z: 1.6, duration: 0.4),
                                          .rotateBy(x: 0, y: 3 * .pi, z: 0, duration: 0.4),
                                          .fadeOut(duration: 0.4)])])
            case 3: // boing boing pop
                let hop = SCNAction.sequence([.moveBy(x: 0, y: 0.2, z: 0, duration: 0.1), .moveBy(x: 0, y: -0.2, z: 0, duration: 0.1)])
                exit = .sequence([hop, hop, .scale(to: CGFloat(s) * 1.7, duration: 0.06), .scale(to: 0.01, duration: 0.08)])
            default: // faints with X eyes and keels over
                exit = .sequence([.run { n in self.crossEyes(n) },
                                  .rotateBy(x: 0, y: 0, z: .pi / 2, duration: 0.25),
                                  .wait(duration: 0.35),
                                  .group([.moveBy(x: 0, y: -0.08, z: 0, duration: 0.25), .fadeOut(duration: 0.25)])])
            }
            germ.runAction(.sequence([exit, .hide()]))
        }

        /// Swaps round pupils for little X's.
        private func crossEyes(_ germ: SCNNode) {
            for p in germ.childNodes where p.name == "pupil" {
                p.isHidden = true
                for a: Float in [.pi / 4, -.pi / 4] {
                    let bar = SCNBox(width: 0.04, height: 0.009, length: 0.006, chamferRadius: 0)
                    let m = SCNMaterial(); m.diffuse.contents = UIColor.black
                    bar.materials = [m]
                    let n = SCNNode(geometry: bar)
                    n.position = p.position
                    n.eulerAngles.z = a
                    germ.addChildNode(n)
                }
            }
        }

        /// A comic word that floats up and fades. Faces +Z, toward the camera at the front of the mouth.
        private func showWord(_ word: String, at position: SCNVector3) {
            let text = SCNText(string: word, extrusionDepth: 0.4)
            text.font = UIFont(name: PixelFont.name, size: 4) ?? .systemFont(ofSize: 4, weight: .black)
            text.flatness = 0.2
            let face = SCNMaterial(); face.diffuse.contents = UIColor.white
            let side = SCNMaterial(); side.diffuse.contents = UIColor(red: 0.11, green: 0.11, blue: 0.16, alpha: 1)
            text.materials = [face, face, side]
            let node = SCNNode(geometry: text)
            let (minB, maxB) = text.boundingBox
            node.pivot = SCNMatrix4MakeTranslation((minB.x + maxB.x) / 2, (minB.y + maxB.y) / 2, 0)
            node.scale = SCNVector3(0.045, 0.045, 0.045)
            // Always turned to the camera, whichever angle it's looking from.
            let holder = SCNNode()
            holder.addChildNode(node)
            holder.constraints = [SCNBillboardConstraint()]
            holder.position = SCNVector3(position.x, position.y + 0.12, position.z + 0.15)
            scene.rootNode.addChildNode(holder)
            let up = SCNAction.moveBy(x: 0, y: 0.35, z: 0, duration: 0.8)
            up.timingMode = .easeOut
            holder.runAction(.sequence([.group([up, .sequence([.wait(duration: 0.45), .fadeOut(duration: 0.35)])]),
                                        .removeFromParentNode()]))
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
                    for g in teeth[i].germs.values.flatMap({ $0 }) { g.isHidden = true }
                }
                return
            }
            brushNode.isHidden = false

            let seg = step.segment
            let isUpper = seg.arch == .upper
            let u = Float(step.position)
            let q: BrushingPlan.Quadrant = isUpper ? (u < 0 ? .upperRight : .upperLeft) : (u < 0 ? .lowerRight : .lowerLeft)
            let activeT = archT(u: u)

            let radialOff: Float = seg.surface == .outside ? 0.32 : (seg.surface == .inside ? -0.32 : 0.0)
            let yOff: Float = seg.surface == .chewing ? (isUpper ? -0.30 : 0.30) : 0.0
            let targetBrushPos = archPosition(t: activeT, isUpper: isUpper, radialOffset: radialOff, yOffset: yOff)

            // Smooth non-shaking brush glide
            let alpha: Float = hasInitialized ? 0.18 : 1.0
            currentBrushPos = lerp(currentBrushPos, targetBrushPos, alpha)
            brushNode.position = currentBrushPos

            // Orient bristles toward the active tooth surface
            let targetYaw = atan2(targetBrushPos.x, targetBrushPos.z)
            let handleFlip: Float = q.isRight ? .pi : 0
            switch seg.surface {
            case .outside:
                brushNode.eulerAngles = SCNVector3(0, targetYaw * 0.4 + handleFlip * 0.15, isUpper ? -0.25 : 0.25)
            case .inside:
                brushNode.eulerAngles = SCNVector3(0, targetYaw * 0.3 + .pi * 0.85, isUpper ? 0.25 : -0.25)
            case .chewing:
                brushNode.eulerAngles = SCNVector3(isUpper ? -.pi / 2.2 : .pi / 2.2, targetYaw * 0.35, 0)
            }

            // Camera framed for the surface being brushed, following the brush along the arch.
            let toothPoint = archPosition(t: activeT, isUpper: isUpper, radialOffset: 0, yOffset: 0)
            let framing = cameraFraming(at: toothPoint, surface: seg.surface, isUpper: isUpper)
            smoothMoveCamera(to: framing.position, lookAt: framing.lookAt, instant: !hasInitialized)
            hasInitialized = true

            for i in teeth.indices {
                let arch: BrushingPlan.Arch = teeth[i].quadrant.isUpper ? .upper : .lower
                let tu = Double(toothU(teeth[i]))
                // Clean (and zap the germs on) every surface the brush has been over.
                for surface in BrushingPlan.Surface.allCases where !teeth[i].cleaned.contains(surface) {
                    guard plan.isBrushed(arch, surface, at: tu, elapsed: elapsed) else { continue }
                    teeth[i].cleaned.insert(surface)
                    for germ in teeth[i].germs[surface] ?? [] where !germ.isHidden { zap(germ) }
                }

                let cleanRatio = CGFloat(teeth[i].cleaned.count) / 3.0
                teeth[i].material.diffuse.contents = blendColor(plaqueColor, cleanColor, t: cleanRatio)

                // The whole crowd on the arch being brushed shows until brushed away.
                let onActiveArch = arch == seg.arch
                for (s, crowd) in teeth[i].germs where !teeth[i].cleaned.contains(s) {
                    for germ in crowd { germ.isHidden = !onActiveArch }
                }
            }
        }

        /// Where the camera sits to show a surface well, looking at `p` on the arch.
        private func cameraFraming(at p: SCNVector3, surface: BrushingPlan.Surface, isUpper: Bool) -> (position: SCNVector3, lookAt: SCNVector3) {
            // Outward direction from the arch center, on the floor plane.
            var ox = p.x, oz = p.z + 0.18
            let len = max(0.001, (ox * ox + oz * oz).squareRoot())
            ox /= len; oz /= len
            let v: Float = isUpper ? 1 : -1
            switch surface {
            case .outside:
                // In front of the cheek side, leaning toward the front of the face.
                var dx = ox, dz = oz + 1.0
                let l = (dx * dx + dz * dz).squareRoot()
                dx /= l; dz /= l
                return (SCNVector3(p.x + dx * 2.4, p.y + v * 0.25, p.z + dz * 2.4), p)
            case .inside:
                // From in front and well below (above for the bottom teeth), looking up into the arch
                // so the tongue side of the side teeth faces the camera.
                return (SCNVector3(p.x * 0.35, p.y - v * 1.7, 2.3), p)
            case .chewing:
                // From in front, tilted to look onto the chewing tops.
                return (SCNVector3(p.x * 0.5, p.y - v * 1.35, 2.5), p)
            }
        }

        /// Position along the arch (-1 = back of the screen's left side ... +1 = back of the right) to jaw-curve t.
        private func archT(u: Float) -> Float {
            0.5 - u * Self.toothCenters[Self.toothCenters.count - 1] / Self.archRadius / Float.pi
        }

        /// A tooth's position along the arch in the same -1...1 units.
        private func toothU(_ tooth: ToothEntry) -> Float {
            let c = Self.toothCenters
            return (tooth.quadrant.isRight ? -1 : 1) * c[tooth.indexInQuadrant] / c[c.count - 1]
        }


        // MARK: - Helpers

        private let plaqueColor = UIColor(red: 0.93, green: 0.89, blue: 0.70, alpha: 1)
        private let cleanColor = UIColor(red: 0.99, green: 1.0, blue: 1.0, alpha: 1)

        /// The camera faces the child: the child's right (`isRight`, `t > 0.5`) is on the screen's left.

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

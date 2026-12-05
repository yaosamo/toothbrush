import SceneKit
import simd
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
    /// King Germ (the boss on the last stretch) was beaten.
    var onKing: () -> Void = {}
    /// Before brushing starts: brush hidden, camera on the panda's face, nothing gets cleaned.
    var waiting = false

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        view.scene = context.coordinator.scene
        // The inside-of-the-mouth pink, so any edge of the view reads as more mouth.
        view.backgroundColor = UIColor(red: 0.86, green: 0.47, blue: 0.53, alpha: 1.0)
        view.antialiasingMode = .multisampling4X
        view.allowsCameraControl = false
        view.autoenablesDefaultLighting = false
        view.isPlaying = true
        return view
    }

    func updateUIView(_ uiView: SCNView, context: Context) {
        context.coordinator.onZap = onZap
        context.coordinator.onKing = onKing
        context.coordinator.update(plan: plan, elapsed: elapsed, waiting: waiting)
    }

    // MARK: - SceneKit Coordinator

    final class Coordinator {
        let scene = SCNScene()
        var onZap: () -> Void = {}
        var onKing: () -> Void = {}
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

        /// King Germ: a big crowned, caped germ on the last stretch of the route. When the brush gets to him he
        /// takes `kingHitsNeeded` hits (shrinking, yelling) before his crown flies off and he spins away.
        private var king: SCNNode?
        private var kingTooth = 0
        private var kingSurface: BrushingPlan.Surface = .outside
        private var kingFightFrom: TimeInterval?
        private var kingHits = 0
        private var kingDone = false
        static let kingHitsNeeded = 5
        static let kingHitEvery: TimeInterval = 0.3
        // Always a close-up of the teeth; starts on the front teeth.
        private static let frontShot = (position: SCNVector3(0, 0, 2.3), lookAt: SCNVector3(0, 0, 0.5))
        private var currentCameraPos = Coordinator.frontShot.position
        private var currentLookAt = Coordinator.frontShot.lookAt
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
            // Full-screen portrait: fit the width, so the whole quadrant (back molars and their germs) stays in frame.
            cameraNode.camera?.projectionDirection = .horizontal
            cameraNode.camera?.fieldOfView = 62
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


            // Gums: one smooth ridge per jaw, the same warm pink as the inside of the mouth so they read as part of it.
            let gumMat = SCNMaterial()
            gumMat.diffuse.contents = UIColor(red: 0.93, green: 0.56, blue: 0.62, alpha: 1)
            gumMat.roughness.contents = 0.5
            gumMat.isDoubleSided = true
            for isUpper in [true, false] {
                let g = gumGeometry(isUpper: isUpper)
                g.materials = [gumMat]
                scene.rootNode.addChildNode(SCNNode(geometry: g))
            }

            // Roof of the mouth inside the upper arch, joining the gums.
            let roof = UIBezierPath(ovalIn: CGRect(x: -1.1, y: -1.05 + 0.18, width: 2.2, height: 2.1))
            roof.flatness = 0.01
            let roofShape = SCNShape(path: roof, extrusionDepth: 0.05)
            let roofMat = SCNMaterial()
            roofMat.diffuse.contents = UIColor(red: 0.88, green: 0.50, blue: 0.56, alpha: 1)
            roofMat.isDoubleSided = true
            roofShape.materials = [roofMat]
            let roofNode = SCNNode(geometry: roofShape)
            roofNode.eulerAngles.x = -.pi / 2
            roofNode.position = SCNVector3(0, 0.86, 0)
            scene.rootNode.addChildNode(roofNode)
        }

        private func setupTeethAndGerms() {
            // 4 quadrants x 5 teeth, like a child's mouth: 2 incisors, a canine, 2 molars, edge to edge.
            for q in BrushingPlan.Quadrant.allCases {
                for idx in 0..<Self.toothKinds.count {
                    // idx 0 = front incisor near midline, last = back molar
                    let t = toothArchT(quadrant: q, indexInQuadrant: idx)
                    let p = archPosition(t: t, isUpper: q.isUpper, radialOffset: 0, yOffset: 0)

                    let kind = Self.toothKinds[idx]
                    let w = CGFloat(Self.toothWidths[idx])
                    let (h, d): (CGFloat, CGFloat) = switch kind {
                    case .incisor: (0.42, 0.20)
                    case .canine: (0.45, 0.24)
                    case .molar: (0.37, 0.31)
                    }

                    let mat = SCNMaterial()
                    mat.diffuse.contents = plaqueColor
                    mat.specular.contents = UIColor(white: 0.7, alpha: 1)
                    mat.shininess = 0.55
                    let shape = toothShape(kind, width: w, height: h, depth: d, upper: q.isUpper)
                    shape.materials = [mat]

                    let toothNode = SCNNode(geometry: shape)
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
                            // On the tooth's own surface: front/back faces at its depth, tops at its biting edge.
                            var p: SCNVector3 = switch surface {
                            case .outside: SCNVector3(0, 0, Float(d) / 2 + 0.05)
                            case .inside: SCNVector3(0, 0, -Float(d) / 2 - 0.05)
                            case .chewing: SCNVector3(0, (q.isUpper ? -1 : 1) * (Float(h) / 2 + 0.02), 0)
                            }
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
        /// A tooth as a rounded, extruded outline seen from the front: flat-edged incisors, a pointed canine,
        /// molars with three bumpy cusps. Upper teeth point down, lower teeth up.
        private func toothShape(_ kind: ToothKind, width w: CGFloat, height h: CGFloat, depth d: CGFloat, upper: Bool) -> SCNShape {
            let hw = w / 2, hh = h / 2
            let p = UIBezierPath()
            // Root (at the gum) is a little narrower than the crown.
            p.move(to: CGPoint(x: -hw * 0.82, y: hh))
            p.addLine(to: CGPoint(x: hw * 0.82, y: hh))
            p.addQuadCurve(to: CGPoint(x: hw, y: hh * 0.1), controlPoint: CGPoint(x: hw * 1.02, y: hh * 0.75))
            switch kind {
            case .incisor:
                p.addLine(to: CGPoint(x: hw * 0.97, y: -hh * 0.72))
                p.addQuadCurve(to: CGPoint(x: -hw * 0.97, y: -hh * 0.72), controlPoint: CGPoint(x: 0, y: -hh * 1.12))
            case .canine:
                p.addLine(to: CGPoint(x: hw * 0.94, y: -hh * 0.35))
                p.addQuadCurve(to: CGPoint(x: 0, y: -hh), controlPoint: CGPoint(x: hw * 0.5, y: -hh * 0.8))
                p.addQuadCurve(to: CGPoint(x: -hw * 0.94, y: -hh * 0.35), controlPoint: CGPoint(x: -hw * 0.5, y: -hh * 0.8))
            case .molar:
                p.addLine(to: CGPoint(x: hw, y: -hh * 0.6))
                let xs: [CGFloat] = [hw, hw / 3, -hw / 3, -hw]
                for k in 0..<3 {
                    p.addQuadCurve(to: CGPoint(x: xs[k + 1], y: -hh * 0.6),
                                   controlPoint: CGPoint(x: (xs[k] + xs[k + 1]) / 2, y: -hh * 1.1))
                }
            }
            p.addLine(to: CGPoint(x: -hw, y: hh * 0.1))
            p.addQuadCurve(to: CGPoint(x: -hw * 0.82, y: hh), controlPoint: CGPoint(x: -hw * 1.02, y: hh * 0.75))
            p.close()
            if !upper { p.apply(CGAffineTransform(scaleX: 1, y: -1)) }
            p.flatness = 0.002

            let shape = SCNShape(path: p, extrusionDepth: d)
            shape.chamferMode = .both
            shape.chamferRadius = min(0.06, d * 0.3)
            // Rounded (not bevelled) edges.
            let profile = UIBezierPath()
            profile.move(to: CGPoint(x: 0, y: 1))
            profile.addQuadCurve(to: CGPoint(x: 1, y: 0), controlPoint: CGPoint(x: 1, y: 1))
            profile.flatness = 0.01
            shape.chamferProfile = profile
            return shape
        }

        /// A smooth gum ridge running along one jaw, as one continuous tube (no bumps between teeth).
        private func gumGeometry(isUpper: Bool) -> SCNGeometry {
            let n = 72, m = 16
            var verts: [SCNVector3] = [], norms: [SCNVector3] = [], idx: [Int32] = []
            let lift: Float = isUpper ? 0.2 : -0.2
            for i in 0...n {
                let t = -0.03 + 1.06 * Float(i) / Float(n)
                let c = archPosition(t: t, isUpper: isUpper, radialOffset: 0, yOffset: lift)
                let out = simd_normalize(simd_float3(c.x, 0, c.z + 0.18))
                for j in 0...m {
                    let a = 2 * Float.pi * Float(j) / Float(m)
                    let normal = out * cos(a) + simd_float3(0, 1, 0) * sin(a)
                    let pos = simd_float3(c.x, c.y, c.z) + out * cos(a) * 0.2 + simd_float3(0, 1, 0) * sin(a) * 0.17
                    verts.append(SCNVector3(pos.x, pos.y, pos.z))
                    norms.append(SCNVector3(normal.x, normal.y, normal.z))
                }
            }
            for i in 0..<n {
                for j in 0..<m {
                    let a = Int32(i * (m + 1) + j), b = a + Int32(m + 1)
                    idx += [a, b, a + 1, a + 1, b, b + 1]
                }
            }
            let g = SCNGeometry(sources: [SCNGeometrySource(vertices: verts), SCNGeometrySource(normals: norms)],
                                elements: [SCNGeometryElement(indices: idx, primitiveType: .triangles)])
            return g
        }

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
            // A tiny fart when it's squashed, with its exit's little sound under it.
            Sounds.shared.play(.germFart, volume: 0.9, minGap: 0.06)
            let sounds: [Sounds.Kind] = [.germSpin, .germSplat, .germZoom, .germBoing, .germFaint]
            Sounds.shared.play(sounds[seed % 5], volume: 0.4, minGap: 0.05)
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
        private func showWord(_ word: String, at position: SCNVector3, scale: Float = 0.045) {
            let text = SCNText(string: word, extrusionDepth: 0.4)
            text.font = UIFont(name: PixelFont.name, size: 4) ?? .systemFont(ofSize: 4, weight: .black)
            text.flatness = 0.2
            let face = SCNMaterial(); face.diffuse.contents = UIColor.white
            let side = SCNMaterial(); side.diffuse.contents = UIColor(red: 0.11, green: 0.11, blue: 0.16, alpha: 1)
            text.materials = [face, face, side]
            let node = SCNNode(geometry: text)
            let (minB, maxB) = text.boundingBox
            node.pivot = SCNMatrix4MakeTranslation((minB.x + maxB.x) / 2, (minB.y + maxB.y) / 2, 0)
            node.scale = SCNVector3(scale, scale, scale)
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

        func update(plan: BrushingPlan, elapsed: TimeInterval, waiting: Bool = false) {
            if waiting {
                brushNode.isHidden = true
                smoothMoveCamera(to: Self.frontShot.position, lookAt: Self.frontShot.lookAt)
                for t in teeth where t.quadrant.isUpper { for g in t.germs.values.flatMap({ $0 }) { g.isHidden = false } }
                return
            }
            guard let step = plan.step(at: elapsed) else {
                // Finished: sparkly front teeth, brush away (and King Germ is beaten if he isn't yet).
                if king != nil, !kingDone { defeatKing() }
                brushNode.isHidden = true
                smoothMoveCamera(to: Self.frontShot.position, lookAt: Self.frontShot.lookAt)
                for i in teeth.indices {
                    teeth[i].material.diffuse.contents = cleanColor
                    for g in teeth[i].germs.values.flatMap({ $0 }) { g.isHidden = true }
                }
                return
            }
            brushNode.isHidden = false
            if king == nil { placeKing(plan) }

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

            // Bristles face the surface being brushed; the handle leads out of the mouth.
            let toothPoint = archPosition(t: activeT, isUpper: isUpper, radialOffset: 0, yOffset: 0)
            let out = outward(at: toothPoint)
            let v: Float = isUpper ? 1 : -1
            let side: Float = u < 0 ? -1 : 1
            let bristle: simd_float3, handle: simd_float3
            switch seg.surface {
            case .outside: bristle = -out; handle = simd_float3(side * 0.8, 0, 0.6)
            case .inside:  bristle = out;  handle = simd_float3(0, -v * 0.35, 1)
            case .chewing: bristle = simd_float3(0, v, 0); handle = simd_float3(side * 1.0, 0, 0.35)  // out the side, not at the camera
            }
            let target = brushOrientation(bristle: bristle, handle: handle)
            brushNode.simdOrientation = hasInitialized ? simd_slerp(brushNode.simdOrientation, target, 0.2) : target

            // Camera framed for the surface being brushed, following the brush along the arch.
            let framing = cameraFraming(at: toothPoint, surface: seg.surface, isUpper: isUpper)
            smoothMoveCamera(to: framing.position, lookAt: framing.lookAt)
            hasInitialized = true

            for i in teeth.indices {
                let arch: BrushingPlan.Arch = teeth[i].quadrant.isUpper ? .upper : .lower
                let tu = Double(toothU(teeth[i]))
                // Clean (and zap the germs on) every surface the brush has been over.
                for surface in BrushingPlan.Surface.allCases where !teeth[i].cleaned.contains(surface) {
                    guard plan.isBrushed(arch, surface, at: tu, elapsed: elapsed) else { continue }
                    teeth[i].cleaned.insert(surface)
                    for germ in teeth[i].germs[surface] ?? [] where !germ.isHidden { zap(germ) }
                    if i == kingTooth, surface == kingSurface, king != nil, kingFightFrom == nil { kingFightFrom = elapsed }
                }

                let cleanRatio = CGFloat(teeth[i].cleaned.count) / 3.0
                teeth[i].material.diffuse.contents = blendColor(plaqueColor, cleanColor, t: cleanRatio)

                // The whole crowd on the arch being brushed shows until brushed away.
                let onActiveArch = arch == seg.arch
                for (s, crowd) in teeth[i].germs where !teeth[i].cleaned.contains(s) {
                    for germ in crowd { germ.isHidden = !onActiveArch }
                }
                if i == kingTooth, let king, !kingDone { king.isHidden = !onActiveArch && kingFightFrom == nil }
            }

            // The boss fight: a hit every so often while the brush is on him (paused brushing pauses it too).
            if let from = kingFightFrom, !kingDone {
                let due = min(Self.kingHitsNeeded, 1 + Int((elapsed - from) / Self.kingHitEvery))
                while kingHits < due { hitKing() }
                if kingHits >= Self.kingHitsNeeded { defeatKing() }
            }
        }

        // MARK: - King Germ

        /// On the middle of the route's last stretch, in front of the germ crowd there.
        private func placeKing(_ plan: BrushingPlan) {
            guard let last = plan.route.last, !teeth.isEmpty else { return }
            let mid = Float((last.from + last.to) / 2)
            let onArch = teeth.indices.filter { (teeth[$0].quadrant.isUpper ? BrushingPlan.Arch.upper : .lower) == last.arch }
            guard let i = onArch.min(by: { abs(toothU(teeth[$0]) - mid) < abs(toothU(teeth[$1]) - mid) }) else { return }
            kingTooth = i
            kingSurface = last.surface
            let upper = teeth[i].quadrant.isUpper
            let node = makeKingNode()
            node.position = switch last.surface {
            case .outside: SCNVector3(0, upper ? -0.02 : 0.02, 0.26)
            case .inside: SCNVector3(0, upper ? -0.02 : 0.02, -0.26)
            case .chewing: SCNVector3(0, (upper ? -1 : 1) * 0.36, 0.05)
            }
            node.isHidden = true
            teeth[i].node.addChildNode(node)
            king = node
        }

        private func makeKingNode() -> SCNNode {
            let root = SCNNode()
            root.name = "king"
            // A big grumpy green germ (no wiggle of its own: the holder bobs).
            let body = makeGermNode(seed: 5)
            body.removeAllActions()
            body.name = "kingBody"
            root.addChildNode(body)

            let gold = SCNMaterial(); gold.diffuse.contents = UIColor(red: 1.0, green: 0.80, blue: 0.20, alpha: 1)
            gold.specular.contents = UIColor.white; gold.shininess = 0.8
            let ruby = SCNMaterial(); ruby.diffuse.contents = UIColor(red: 0.90, green: 0.15, blue: 0.25, alpha: 1)
            let crown = SCNNode()
            crown.name = "crown"
            let band = SCNCylinder(radius: 0.06, height: 0.035)
            band.materials = [gold]
            crown.addChildNode(SCNNode(geometry: band))
            for k in 0..<5 {
                let a = Float(k) / 5 * 2 * .pi
                let spike = SCNCone(topRadius: 0, bottomRadius: 0.016, height: 0.05)
                spike.materials = [gold]
                let n = SCNNode(geometry: spike)
                n.position = SCNVector3(cos(a) * 0.05, 0.04, sin(a) * 0.05)
                crown.addChildNode(n)
                let jewel = SCNSphere(radius: 0.008)
                jewel.materials = [ruby]
                let j = SCNNode(geometry: jewel)
                j.position = SCNVector3(cos(a) * 0.062, 0.0, sin(a) * 0.062)
                crown.addChildNode(j)
            }
            crown.position = SCNVector3(0, 0.115, 0)
            crown.eulerAngles.z = 0.15
            root.addChildNode(crown)

            // A royal red cape behind.
            let capeMat = SCNMaterial(); capeMat.diffuse.contents = UIColor(red: 0.78, green: 0.12, blue: 0.18, alpha: 1)
            capeMat.isDoubleSided = true
            let cape = SCNPlane(width: 0.24, height: 0.2)
            cape.materials = [capeMat]
            let capeNode = SCNNode(geometry: cape)
            capeNode.position = SCNVector3(0, -0.02, -0.07)
            capeNode.eulerAngles.x = 0.2
            root.addChildNode(capeNode)

            root.scale = SCNVector3(1.9, 1.9, 1.9)
            let bob = SCNAction.moveBy(x: 0, y: 0.03, z: 0, duration: 0.45)
            bob.timingMode = .easeInEaseOut
            root.runAction(.repeatForever(.sequence([bob, bob.reversed()])), forKey: "bob")
            return root
        }

        private static let kingWords = ["OOF!", "OW!", "MY CROWN!", "NOT FAIR!", "NOOO!"]

        private func hitKing() {
            guard let king else { return }
            kingHits += 1
            let s = king.scale.x * 0.88
            king.runAction(.sequence([
                .customAction(duration: 0.08) { n, _ in n.scale = SCNVector3(s * 1.3, s * 0.7, s) },
                .customAction(duration: 0.12) { n, _ in n.scale = SCNVector3(s, s, s) },
            ]))
            let at = king.presentation.worldPosition
            showWord(Self.kingWords[(kingHits - 1) % Self.kingWords.count],
                     at: SCNVector3(at.x + Float(kingHits % 2 == 0 ? 0.18 : -0.18), at.y + 0.1, at.z))
            Sounds.shared.play(.germSplat, volume: 0.7)
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        }

        private func defeatKing() {
            guard let king, !kingDone else { return }
            kingDone = true
            let at = king.presentation.worldPosition
            // The crown flies off, spinning.
            if let crown = king.childNode(withName: "crown", recursively: false) {
                let world = crown.presentation.worldTransform
                crown.removeFromParentNode()
                crown.transform = world
                scene.rootNode.addChildNode(crown)
                crown.runAction(.sequence([
                    .group([.moveBy(x: 0.3, y: 0.9, z: 0.6, duration: 0.9), .rotateBy(x: 0, y: 6 * .pi, z: 1, duration: 0.9),
                            .sequence([.wait(duration: 0.6), .fadeOut(duration: 0.3)])]),
                    .removeFromParentNode(),
                ]))
            }
            king.removeAllActions()
            king.runAction(.sequence([
                .group([.rotateBy(x: 0, y: 0, z: 6 * .pi, duration: 0.7), .moveBy(x: -0.4, y: 0.5, z: 0.5, duration: 0.7),
                        .scale(to: 0.05, duration: 0.7)]),
                .hide(),
            ]))
            showWord("KING GERM", at: SCNVector3(at.x, at.y + 0.2, at.z), scale: 0.07)
            showWord("DEFEATED!", at: SCNVector3(at.x, at.y + 0.02, at.z), scale: 0.07)
            Sounds.shared.play(.germZoom)
            Sounds.shared.play(.boing, volume: 0.8)
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            let zap = onZap, won = onKing
            DispatchQueue.main.async { zap(); won() }
        }

        /// Unit vector pointing away from the arch center (on the floor plane) at `p`.
        private func outward(at p: SCNVector3) -> simd_float3 {
            simd_normalize(simd_float3(p.x, 0, p.z + 0.18))
        }

        /// Turns the brush so its bristles (local -Z) point along `bristle` and its handle (local -X) along `handle`.
        private func brushOrientation(bristle: simd_float3, handle: simd_float3) -> simd_quatf {
            let z = -simd_normalize(bristle)
            var x = -handle
            x -= simd_dot(x, z) * z
            if simd_length(x) < 1e-3 { x = simd_float3(1, 0, 0) - z.x * z }
            x = simd_normalize(x)
            let y = simd_cross(z, x)
            return simd_quatf(simd_float3x3(columns: (x, y, z)))
        }

        /// Where the camera sits to show a surface well. It always stays in front of the panda's face
        /// and looks in through the mouth.
        private func cameraFraming(at p: SCNVector3, surface: BrushingPlan.Surface, isUpper: Bool) -> (position: SCNVector3, lookAt: SCNVector3) {
            // The camera always stays between the jaws, at or above the tongue (top surface ≈ y -0.67),
            // the way you could actually look into a mouth: never underneath the tongue.
            switch surface {
            case .outside:
                // In front and slightly to the side, so the outer faces of back teeth show.
                // Top teeth from a little above; bottom teeth from a little above too (not from under the tongue).
                return (SCNVector3(max(-1.4, min(1.4, p.x * 1.2)), isUpper ? p.y + 0.25 : p.y + 0.15, 2.3), p)
            case .inside:
                // From between the jaws, looking up into the top arch or down into the bottom one.
                return (SCNVector3(p.x * 0.3, isUpper ? -0.2 : 0.2, 1.9), p)
            case .chewing:
                // From between the jaws, onto the chewing tops.
                return (SCNVector3(p.x * 0.45, isUpper ? -0.15 : 0.15, 2.1), p)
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
        enum ToothKind { case incisor, canine, molar }
        static let toothKinds: [ToothKind] = [.incisor, .incisor, .canine, .molar, .molar]
        static let toothWidths: [Float] = [0.27, 0.23, 0.25, 0.31, 0.35]
        static let toothSeam: Float = 0.004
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

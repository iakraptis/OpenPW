#region Copyright & License Information
/*
 * Copyright (c) The OpenPW Developers and Contributors
 * This file is part of OpenPW, which is free software. It is made
 * available to you under the terms of the GNU General Public License
 * as published by the Free Software Foundation, either version 3 of
 * the License, or (at your option) any later version. For more
 * information, see COPYING.
 */
#endregion

using System;
using System.Numerics;
using OpenRA.Graphics;
using OpenRA.Primitives;

namespace OpenRA.Mods.Pw.Effects
{
	// A horizontal effect sprite (a whip, a beam) stretched between two places: its pivot on the first, rotated to point at
	// the second and scaled so its reach spans the gap. The engine rotates a sprite about its centre, so the centre is
	// placed one rotated pivot-to-centre distance from the start.
	public sealed class WhipRenderable : IRenderable, IFinalizedRenderable
	{
		readonly Sprite sprite;
		readonly PaletteReference palette;
		readonly WPos end;
		readonly float pivotToCentre, reach, minScale, maxScale;

		public WPos Pos { get; }
		public int ZOffset => 0;
		public bool IsDecoration => true;

		// pivotToCentre: pixels from the pivot to the sprite's centre, along the sprite's x axis; reach: pixels from the
		// pivot to the far end of the effect at scale 1.
		public WhipRenderable(Sprite sprite, PaletteReference palette, WPos start, WPos end, float pivotToCentre, float reach,
			float minScale, float maxScale)
		{
			this.sprite = sprite;
			this.palette = palette;
			Pos = start;
			this.end = end;
			this.pivotToCentre = pivotToCentre;
			this.reach = reach;
			this.minScale = minScale;
			this.maxScale = maxScale;
		}

		public IRenderable WithZOffset(int newOffset) => this;
		public IRenderable OffsetBy(in WVec offset) =>
			new WhipRenderable(sprite, palette, Pos + offset, end + offset, pivotToCentre, reach, minScale, maxScale);

		public IRenderable AsDecoration() => this;
		public IFinalizedRenderable PrepareRender(WorldRenderer wr) => this;

		public void Render(WorldRenderer wr)
		{
			var a = wr.Screen3DPxPosition(Pos);
			var b = wr.Screen3DPxPosition(end);
			var dx = b.X - a.X;
			var dy = b.Y - a.Y;
			var length = MathF.Sqrt(dx * dx + dy * dy);
			if (length < 1)
				return;

			var angle = MathF.Atan2(dy, dx);
			var scale = Math.Clamp(length / reach, minScale, maxScale);
			var centre = new Vector3(a.X + MathF.Cos(angle) * pivotToCentre * scale, a.Y + MathF.Sin(angle) * pivotToCentre * scale, a.Z);
			var topLeft = new Vector3(centre.X - 0.5f * scale * sprite.Size.X, centre.Y - 0.5f * scale * sprite.Size.Y, centre.Z);

			// The angle is measured on screen, where y points down (clockwise positive); the renderer turns a sprite
			// counter-clockwise for a positive rotation (Util.RotateQuadInto rotates by its negative), hence -angle.
			Game.Renderer.WorldSpriteRenderer.DrawSprite(sprite, palette, topLeft, scale, new Vector3(1, 1, 1), 1f, -angle);
		}

		public void RenderDebugGeometry(WorldRenderer wr) { }

		public Rectangle ScreenBounds(WorldRenderer wr)
		{
			var a = wr.ScreenPxPosition(Pos);
			var b = wr.ScreenPxPosition(end);
			var margin = (int)(maxScale * Math.Max(sprite.Size.X, sprite.Size.Y));
			return Rectangle.FromLTRB(Math.Min(a.X, b.X) - margin, Math.Min(a.Y, b.Y) - margin, Math.Max(a.X, b.X) + margin,
				Math.Max(a.Y, b.Y) + margin);
		}
	}
}
